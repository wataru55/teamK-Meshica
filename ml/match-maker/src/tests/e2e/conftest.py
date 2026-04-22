from __future__ import annotations

import socket
from collections.abc import Iterator
from concurrent import futures
from dataclasses import dataclass

import grpc
import pytest

from generated.internal.matchmaking.v1.matching_pb2_grpc import MatchmakingServiceStub
from generated.internal.matchmaking.v1.matching_pb2_grpc import add_MatchmakingServiceServicer_to_server
from matching.domain.repository.match_candidate_repository import MatchCandidateRepository
from server import build_servicer

_CHANNEL_READY_TIMEOUT_SEC = 5.0
# テスト用の server 側スレッドプール。並列 client 負荷テストのボトルネックを避けるため、
# production default (GRPC_MAX_WORKERS=10) より少し大きめ。
_TEST_SERVER_MAX_WORKERS = 16


@dataclass(frozen=True, slots=True)
class GrpcServerHandle:
    stub: MatchmakingServiceStub
    address: str
    algorithm: str


def _find_free_port() -> int:
    with socket.socket(socket.AF_INET, socket.SOCK_STREAM) as sock:
        sock.bind(("", 0))
        return sock.getsockname()[1]


def start_grpc_server(
    algorithm: str,
    repository: MatchCandidateRepository | None = None,
) -> tuple[grpc.Server, grpc.Channel, GrpcServerHandle]:
    """E2E テスト用の gRPC server を生起する helper（fixture 以外からも呼べる）。"""
    port = _find_free_port()
    server = grpc.server(futures.ThreadPoolExecutor(max_workers=_TEST_SERVER_MAX_WORKERS))
    add_MatchmakingServiceServicer_to_server(
        build_servicer(algorithm, repository=repository), server
    )
    server.add_insecure_port(f"[::]:{port}")
    server.start()

    address = f"localhost:{port}"
    channel = grpc.insecure_channel(address)
    grpc.channel_ready_future(channel).result(timeout=_CHANNEL_READY_TIMEOUT_SEC)
    stub = MatchmakingServiceStub(channel)
    handle = GrpcServerHandle(stub=stub, address=address, algorithm=algorithm)
    return server, channel, handle


@pytest.fixture(scope="function")
def grpc_server(request: pytest.FixtureRequest) -> Iterator[GrpcServerHandle]:
    algorithm: str = request.param
    server, channel, handle = start_grpc_server(algorithm)
    try:
        yield handle
    finally:
        channel.close()
        server.stop(grace=None)

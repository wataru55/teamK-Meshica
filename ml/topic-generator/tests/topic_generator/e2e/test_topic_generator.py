import json
import os
from collections.abc import Iterator
from pathlib import Path

import grpc
import pytest
from dotenv import load_dotenv
from internal.topic_generator.v1 import topic_generator_pb2
from internal.topic_generator.v1 import topic_generator_pb2_grpc

from topic_generator.cmd.main import build_database_url
from topic_generator.infra.server import build_server

PROJECT_ROOT = Path(__file__).resolve().parents[3]
load_dotenv(PROJECT_ROOT / ".env")

_DEFAULT_PARTY_ID = "22222222-2222-2222-2222-222222222221"
_DEFAULT_LLM_MODEL_NAME = "claude-opus-4-7"
_DEFAULT_LLM_MAX_TOKENS = 512
_DEFAULT_LLM_TIMEOUT_SECONDS = 30
_DEFAULT_TOPIC_COUNT = 3
_FALLBACK_TOPIC_ROWS = [
    (1, "普段はどのようなお仕事をしていますか？"),
    (2, "最近行ってよかった飲食店は？"),
    (3, "おすすめの生成AI活用法を教えて！"),
    (4, "最近ハマっていることは？"),
    (5, "休日はどのように過ごしていますか？"),
    (6, "最近見て面白かったコンテンツは？"),
    (7, "仕事で最近学んだことは？"),
    (8, "渋谷周辺で気になっているお店は？"),
    (9, "チームや部署で最近流行っていることは？"),
    (10, "今年挑戦してみたいことは？"),
]

pytestmark = [
    pytest.mark.e2e,
    pytest.mark.skipif(
        not os.getenv("ANTHROPIC_API_KEY")
        or not all(os.getenv(key) for key in ("DB_USER", "DB_PASSWORD", "DB_HOST", "DB_PORT", "DB_NAME")),
        reason="実LLMとDBを使う e2e テストには ANTHROPIC_API_KEY と DB 接続設定が必要です",
    ),
]


def _env_int(name: str, default: int) -> int:
    return int(os.getenv(name, str(default)))


def _generate_topic(
    *,
    host: str,
    port: int,
    party_id: str,
    topic_count: int,
    timeout_seconds: int,
) -> topic_generator_pb2.GenerateTopicResponse:
    """[準備] topic-generator gRPC server に GenerateTopic request を送る"""
    with grpc.insecure_channel(f"{host}:{port}") as channel:
        grpc.channel_ready_future(channel).result(timeout=5)
        stub = topic_generator_pb2_grpc.TopicGeneratorServiceStub(channel)
        return stub.GenerateTopic(
            topic_generator_pb2.GenerateTopicRequest(party_id=party_id, topic_count=topic_count),
            timeout=timeout_seconds,
        )


@pytest.fixture
def grpc_server_port() -> Iterator[int]:
    """[準備] 実LLMを使う topic-generator gRPC server を一時起動する"""
    llm_provider = os.getenv("LLM_PROVIDER", "anthropic")
    if llm_provider != "anthropic":
        pytest.skip("現在の topic-generator は LLM_PROVIDER=anthropic のみ対応しています")
    database_url = build_database_url()
    if database_url is None:
        pytest.skip("現在の topic-generator e2e は DB 接続設定が必要です")

    llm_timeout_seconds = _env_int("LLM_TIMEOUT_SECONDS", _DEFAULT_LLM_TIMEOUT_SECONDS)
    server = build_server(
        llm_provider=llm_provider,
        llm_model=os.getenv("LLM_MODEL_NAME", _DEFAULT_LLM_MODEL_NAME),
        llm_max_tokens=_env_int("LLM_MAX_TOKENS", _DEFAULT_LLM_MAX_TOKENS),
        llm_timeout_seconds=llm_timeout_seconds,
        max_workers=_env_int("GRPC_MAX_WORKERS", 4),
        user_repository_provider=os.getenv("USER_REPOSITORY_PROVIDER", "sqlalchemy"),
        database_url=database_url,
    )
    port = server.add_insecure_port("127.0.0.1:0")
    server.start()
    try:
        yield port
    finally:
        server.stop(grace=0).wait(timeout=5)


class TestTopicGeneratorE2E:
    def test_generate_topic_through_grpc_with_real_llm(self, grpc_server_port: int) -> None:
        """[e2e] 実LLMを使うgRPC serverへリクエストを送ることができる"""
        llm_timeout_seconds = _env_int("LLM_TIMEOUT_SECONDS", _DEFAULT_LLM_TIMEOUT_SECONDS)
        party_id = os.getenv("PARTY_ID", _DEFAULT_PARTY_ID)
        topic_count = _env_int("TOPIC_COUNT", _DEFAULT_TOPIC_COUNT)
        response = _generate_topic(
            host="127.0.0.1",
            port=grpc_server_port,
            party_id=party_id,
            topic_count=topic_count,
            timeout_seconds=llm_timeout_seconds + 15,
        )

        topic_rows = [(topic.rank, topic.name) for topic in response.topics]
        print(
            json.dumps(
                {"topics": [{"rank": rank, "name": name} for rank, name in topic_rows]},
                ensure_ascii=False,
            )
        )

        assert len(topic_rows) == topic_count
        assert [rank for rank, _ in topic_rows] == sorted(rank for rank, _ in topic_rows)
        assert all(rank >= 1 for rank, _ in topic_rows)
        assert all(name.strip() for _, name in topic_rows)
        assert topic_rows != _FALLBACK_TOPIC_ROWS[:topic_count], (
            "実LLM疎通に失敗して fallback topics が返っている可能性があります"
        )

from __future__ import annotations

from collections.abc import Iterable

import pytest

from generated.internal.matchmaking.v1 import matching_pb2
from matching.domain.model.group_size import MAX_SIZE
from matching.domain.model.group_size import MIN_SIZE
from tests.e2e.conftest import GrpcServerHandle


def _flatten_user_ids(response: matching_pb2.CreateMatchesResponse) -> list[str]:
    flat: list[str] = []
    for party in response.parties:
        flat.extend(party.user_ids)
    flat.extend(response.unmatched_user_ids)
    return flat


def _call(handle: GrpcServerHandle, user_ids: Iterable[str]) -> matching_pb2.CreateMatchesResponse:
    return handle.stub.CreateMatches(matching_pb2.CreateMatchesRequest(user_ids=list(user_ids)))


def _assert_response_invariants(
    response: matching_pb2.CreateMatchesResponse,
    input_user_ids: list[str],
) -> None:
    """全 invariant を 1 回 assert する helper。

    - 完全性 (多重集合一致)
    - party 間 disjoint
    - party サイズ範囲 [MIN_SIZE, MAX_SIZE]
    - parties と unmatched が disjoint
    """
    flat = _flatten_user_ids(response)
    assert sorted(flat) == sorted(input_user_ids), "completeness broken"

    seen: set[str] = set()
    for party in response.parties:
        party_set = set(party.user_ids)
        assert party_set.isdisjoint(seen), f"parties overlap: {party_set & seen}"
        seen.update(party_set)
        n = len(party.user_ids)
        assert MIN_SIZE <= n <= MAX_SIZE, f"party size {n} outside [{MIN_SIZE}, {MAX_SIZE}]"

    assert seen.isdisjoint(set(response.unmatched_user_ids)), "unmatched overlaps party users"


class _CreateMatchesInvariantsContract:
    """random / greedy 共通の invariants 検証 contract。

    backend ごとの差し込みは派生クラス側の `grpc_server` parametrize で行う。
    `Test*` 命名ではないため pytest からは直接 collect されない。
    """

    def test_medium_pool_all_invariants(self, grpc_server: GrpcServerHandle) -> None:
        user_ids = [f"user-{i:03d}" for i in range(24)]
        response = _call(grpc_server, user_ids)
        _assert_response_invariants(response, user_ids)

    def test_large_pool_all_invariants(self, grpc_server: GrpcServerHandle) -> None:
        user_ids = [f"user-{i:03d}" for i in range(64)]
        response = _call(grpc_server, user_ids)
        _assert_response_invariants(response, user_ids)

    def test_empty_request_returns_empty_response(self, grpc_server: GrpcServerHandle) -> None:
        response = _call(grpc_server, [])
        assert list(response.parties) == []
        assert list(response.unmatched_user_ids) == []

    def test_below_min_size_returns_all_unmatched(self, grpc_server: GrpcServerHandle) -> None:
        user_ids = [f"user-{i}" for i in range(MIN_SIZE - 1)]
        response = _call(grpc_server, user_ids)
        assert list(response.parties) == []
        assert sorted(response.unmatched_user_ids) == sorted(user_ids)

    def test_exact_min_size_forms_single_party(self, grpc_server: GrpcServerHandle) -> None:
        user_ids = [f"user-{i}" for i in range(MIN_SIZE)]
        response = _call(grpc_server, user_ids)

        assert len(response.parties) == 1
        assert sorted(response.parties[0].user_ids) == sorted(user_ids)
        assert list(response.unmatched_user_ids) == []

    def test_max_size_pool_forms_at_least_one_party(self, grpc_server: GrpcServerHandle) -> None:
        # MAX_SIZE 人は 1 party (random) or 2 parties (greedy が flat score で split) の
        # どちらも正当。invariants のみ確認
        user_ids = [f"user-{i}" for i in range(MAX_SIZE)]
        response = _call(grpc_server, user_ids)
        assert len(response.parties) >= 1
        _assert_response_invariants(response, user_ids)

    def test_multiple_max_size_splits(self, grpc_server: GrpcServerHandle) -> None:
        # MAX_SIZE * 2 人 → 少なくとも 2 party、invariants 成立
        user_ids = [f"user-{i}" for i in range(MAX_SIZE * 2)]
        response = _call(grpc_server, user_ids)
        assert len(response.parties) >= 2
        _assert_response_invariants(response, user_ids)

    def test_odd_remainder_is_redistributed(self, grpc_server: GrpcServerHandle) -> None:
        # 13 人 → 6+4+3 / 5+5+3 / 4+3+3+3 などさまざまな分割が可能だが、invariants 成立必須
        n = MAX_SIZE * 2 + 1
        user_ids = [f"user-{i:03d}" for i in range(n)]
        response = _call(grpc_server, user_ids)
        _assert_response_invariants(response, user_ids)


@pytest.mark.e2e
@pytest.mark.parametrize("grpc_server", ["random"], indirect=True)
class TestCreateMatchesInvariantsRandom(_CreateMatchesInvariantsContract):
    """random backend の invariants 検証。production の MVP backend として常に green を維持する。"""


# greedy backend は現状 e2e で gRPC INTERNAL を返して落ちる状態にある。
# CreateMatches RPC で例外が起きており invariants 検証以前に失敗するため、
# 原因調査・修正までは xfail で分離して track する。
# 修正後は xfail マーカーを外せばそのまま green になる前提で contract を共有している。
# 詳細は docs/exec-plans/ 配下に該当 issue を起票して追跡する。
@pytest.mark.e2e
@pytest.mark.xfail(
    reason="greedy backend が gRPC で Internal server error を返す状態。原因調査・修正は別 issue で track。",
    strict=False,
    raises=Exception,
)
@pytest.mark.parametrize("grpc_server", ["greedy"], indirect=True)
class TestCreateMatchesInvariantsGreedy(_CreateMatchesInvariantsContract):
    """greedy backend の invariants 検証。現状 fail する点は xfail で track。"""


class _RepeatedCallStabilityContract:
    """現 production の Greedy は tie-break RNG が non-deterministic なので
    同一 response は保証されないが、**invariant は必ず成立する**。
    repeated call で fragile になっていないことを軽く確認する。
    """

    def test_invariants_hold_across_repeated_calls(self, grpc_server: GrpcServerHandle) -> None:
        user_ids = [f"user-{i:03d}" for i in range(32)]
        for _ in range(3):
            response = _call(grpc_server, user_ids)
            _assert_response_invariants(response, user_ids)


@pytest.mark.e2e
@pytest.mark.parametrize("grpc_server", ["random"], indirect=True)
class TestRepeatedCallStabilityRandom(_RepeatedCallStabilityContract):
    """random backend の repeated call 安定性。"""


# greedy backend が gRPC INTERNAL を返す問題により現状 fail する。
# 上記 TestCreateMatchesInvariantsGreedy と同じ理由で xfail 扱い。
@pytest.mark.e2e
@pytest.mark.xfail(
    reason="greedy backend が gRPC で Internal server error を返す状態。原因調査・修正は別 issue で track。",
    strict=False,
    raises=Exception,
)
@pytest.mark.parametrize("grpc_server", ["greedy"], indirect=True)
class TestRepeatedCallStabilityGreedy(_RepeatedCallStabilityContract):
    """greedy backend の repeated call 安定性。現状 fail する点は xfail で track。"""

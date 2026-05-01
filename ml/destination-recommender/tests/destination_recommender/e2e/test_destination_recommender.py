import json
import logging
import os
from collections.abc import Iterator
from concurrent import futures
from pathlib import Path

import grpc
import pytest
from dotenv import load_dotenv
from internal.destination_recommender.v1 import destination_recommender_pb2
from internal.destination_recommender.v1 import destination_recommender_pb2_grpc

from destination_recommender.domain.entities import User
from destination_recommender.domain.repositories import IUserRepository
from destination_recommender.infra.server import DestinationRecommenderServicer
from destination_recommender.infra.service import ClaudeLLM
from destination_recommender.infra.service import DestinationRecommenderService
from destination_recommender.infra.service import GooglePlacesNearbyDestination
from destination_recommender.usecase.recommend_destination import RecommendDestinationUseCase

PROJECT_ROOT = Path(__file__).resolve().parents[3]
load_dotenv(PROJECT_ROOT / ".env")

_E2E_USERS: list[User] = [
    User(
        id="1",
        bio="肉が好きなエンジニア",
        latitude=35.6627,
        longitude=139.6955,
    ),
    User(
        id="2",
        bio="ハンバーグが好きなエンジニア",
        latitude=35.6627,
        longitude=139.6955,
    ),
    User(
        id="3",
        bio="カフェが好きなエンジニア",
        latitude=35.6627,
        longitude=139.6955,
    ),
]
_DEFAULT_PARTY_ID = "debug-party"
_DEFAULT_LLM_MODEL_NAME = "claude-opus-4-7"
_DEFAULT_LLM_MAX_TOKENS = 8192
_DEFAULT_LLM_TIMEOUT_SECONDS = 30
_DEFAULT_SEARCH_CANDIDATES_PER_FOOD_TYPE = 20
_DEFAULT_SEARCH_RADIUS_METERS = 800.0
_DEFAULT_MAX_DESTINATION_COUNT = 5
_DEFAULT_GRPC_MAX_WORKERS = 4

pytestmark = [
    pytest.mark.e2e,
    pytest.mark.skipif(
        not os.getenv("ANTHROPIC_API_KEY") or not os.getenv("GOOGLE_MAPS_API_KEY"),
        reason="実LLMと Google Places API を使う e2e テストには ANTHROPIC_API_KEY と GOOGLE_MAPS_API_KEY が必要です",
    ),
]


def _env_int(name: str, default: int) -> int:
    return int(os.getenv(name, str(default)))


def _env_float(name: str, default: float) -> float:
    return float(os.getenv(name, str(default)))


def _parse_excluded_destination_names(excluded_destination_names: str) -> list[str]:
    """[準備] カンマ区切りの除外目的地名を gRPC request 用に正規化する"""
    return [
        destination_name.strip()
        for destination_name in excluded_destination_names.split(",")
        if destination_name.strip()
    ]


class E2EUserRepository(IUserRepository):
    """[準備] e2e 用の固定ユーザーを返す repository"""

    def get_users_by_party_id(self, party_id: str) -> list[User]:
        """[準備] 指定 party に対して e2e 用ユーザーを返す"""
        return _E2E_USERS


def _build_e2e_server(
    *,
    search_nearby_provider: str,
    google_maps_api_key: str | None,
    search_candidates_per_food_type: int,
    llm_provider: str,
    llm_model: str,
    llm_max_tokens: int,
    llm_timeout_seconds: int,
    search_radius_meters: float,
    max_workers: int,
) -> grpc.Server:
    """[準備] e2e 用 repository を組み込んだ gRPC server を構築する"""
    if search_nearby_provider != GooglePlacesNearbyDestination._DEFAULT_PROVIDER:
        raise ValueError(f"unsupported SEARCH_NEARBY_PROVIDER: {search_nearby_provider}")
    if llm_provider != ClaudeLLM._DEFAULT_PROVIDER:
        raise ValueError(f"unsupported LLM_PROVIDER: {llm_provider}")

    server = grpc.server(futures.ThreadPoolExecutor(max_workers=max_workers))
    search_nearby_destination_tool = GooglePlacesNearbyDestination(
        api_key=google_maps_api_key,
        max_result_count=search_candidates_per_food_type,
    )
    llm = ClaudeLLM(
        provider=llm_provider,
        model=llm_model,
        max_tokens=llm_max_tokens,
        timeout_seconds=llm_timeout_seconds,
    )
    destination_recommend_service = DestinationRecommenderService(
        search_nearby_destination_tool=search_nearby_destination_tool,
        llm=llm,
        radius=search_radius_meters,
    )
    use_case = RecommendDestinationUseCase(E2EUserRepository(), destination_recommend_service)
    destination_recommender_pb2_grpc.add_DestinationRecommenderServiceServicer_to_server(
        DestinationRecommenderServicer(use_case),
        server,
    )
    return server


def _get_destination_recommendation(
    *,
    host: str,
    port: int,
    party_id: str,
    max_destination_count: int,
    excluded_destination_names: list[str],
    timeout_seconds: int,
) -> destination_recommender_pb2.GetDestinationRecommendationResponse:
    """[準備] destination-recommender gRPC server に推薦 request を送る"""
    with grpc.insecure_channel(f"{host}:{port}") as channel:
        grpc.channel_ready_future(channel).result(timeout=5)
        stub = destination_recommender_pb2_grpc.DestinationRecommenderServiceStub(channel)
        return stub.GetDestinationRecommendation(
            destination_recommender_pb2.GetDestinationRecommendationRequest(
                party_id=party_id,
                max_destination_count=max_destination_count,
                blacklist=[
                    destination_recommender_pb2.PlaceID(value=destination_name)
                    for destination_name in excluded_destination_names
                ],
            ),
            timeout=timeout_seconds,
        )


@pytest.fixture
def grpc_server_port() -> Iterator[int]:
    """[準備] 実LLMと Google Places API を使う destination-recommender gRPC server を一時起動する"""
    llm_provider = os.getenv("LLM_PROVIDER", "anthropic")
    if llm_provider != "anthropic":
        pytest.skip("現在の destination-recommender は LLM_PROVIDER=anthropic のみ対応しています")

    search_nearby_provider = os.getenv("SEARCH_NEARBY_PROVIDER", "google")
    if search_nearby_provider != "google":
        pytest.skip("現在の destination-recommender は SEARCH_NEARBY_PROVIDER=google のみ対応しています")

    llm_timeout_seconds = _env_int("LLM_TIMEOUT_SECONDS", _DEFAULT_LLM_TIMEOUT_SECONDS)
    server = _build_e2e_server(
        search_nearby_provider=search_nearby_provider,
        google_maps_api_key=os.getenv("GOOGLE_MAPS_API_KEY"),
        search_candidates_per_food_type=_env_int(
            "SEARCH_CANDIDATES_PER_FOOD_TYPE",
            _DEFAULT_SEARCH_CANDIDATES_PER_FOOD_TYPE,
        ),
        llm_provider=llm_provider,
        llm_model=os.getenv("LLM_MODEL_NAME", _DEFAULT_LLM_MODEL_NAME),
        llm_max_tokens=_env_int("LLM_MAX_TOKENS", _DEFAULT_LLM_MAX_TOKENS),
        llm_timeout_seconds=llm_timeout_seconds,
        search_radius_meters=_env_float("SEARCH_RADIUS_METERS", _DEFAULT_SEARCH_RADIUS_METERS),
        max_workers=_env_int("GRPC_MAX_WORKERS", _DEFAULT_GRPC_MAX_WORKERS),
    )
    port = server.add_insecure_port("127.0.0.1:0")
    server.start()
    try:
        yield port
    finally:
        server.stop(grace=0).wait(timeout=5)


class TestDestinationRecommenderE2E:
    def test_get_destination_recommendation_through_grpc_with_real_tools(
        self,
        grpc_server_port: int,
        caplog: pytest.LogCaptureFixture,
    ) -> None:
        """[e2e] 実LLMと Google Places API を使うgRPC serverへリクエストを送ることができる"""
        caplog.set_level(logging.WARNING)
        llm_timeout_seconds = _env_int("LLM_TIMEOUT_SECONDS", _DEFAULT_LLM_TIMEOUT_SECONDS)
        max_destination_count = _env_int("MAX_DESTINATION_COUNT", _DEFAULT_MAX_DESTINATION_COUNT)
        excluded_destination_names = _parse_excluded_destination_names(os.getenv("EXCLUDED_DESTINATION_NAMES", ""))
        response = _get_destination_recommendation(
            host="127.0.0.1",
            port=grpc_server_port,
            party_id=os.getenv("PARTY_ID", _DEFAULT_PARTY_ID),
            max_destination_count=max_destination_count,
            excluded_destination_names=excluded_destination_names,
            timeout_seconds=llm_timeout_seconds * 2 + 30,
        )

        destination_rows = [
            (
                destination.rank,
                destination.name,
                destination.latitude,
                destination.longitude,
                destination.url,
                destination.id.value,
            )
            for destination in response.destinations
        ]
        print(
            json.dumps(
                {
                    "destinations": [
                        {
                            "rank": rank,
                            "name": name,
                            "latitude": latitude,
                            "longitude": longitude,
                            "url": url,
                            "place_id": place_id,
                        }
                        for rank, name, latitude, longitude, url, place_id in destination_rows
                    ]
                },
                ensure_ascii=False,
            )
        )

        assert response.HasField("timestamp")
        assert destination_rows
        if max_destination_count > 0:
            assert len(destination_rows) <= max_destination_count
        assert [rank for rank, *_ in destination_rows] == sorted(rank for rank, *_ in destination_rows)
        assert all(rank >= 1 for rank, *_ in destination_rows)
        assert all(name.strip() for _, name, *_ in destination_rows)
        assert all(latitude and longitude for _, _, latitude, longitude, *_ in destination_rows)
        assert all(url.startswith("https://") for *_, url, _ in destination_rows)
        assert all(place_id.strip() for *_, place_id in destination_rows)
        assert all(name not in excluded_destination_names for _, name, *_ in destination_rows)
        assert not any("fallback triggered" in record.getMessage() for record in caplog.records), (
            "実LLM疎通に失敗して fallback destinations が返っている可能性があります"
        )

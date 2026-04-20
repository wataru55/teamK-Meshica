import os
from concurrent import futures
from datetime import UTC
from datetime import datetime

import grpc
from dotenv import load_dotenv
from google.protobuf.timestamp_pb2 import Timestamp

from destination_recommender.domain.entities import Destination
from destination_recommender.domain.repositories import IUserRepository
from destination_recommender.domain.service import IDestinationRecommendService
from destination_recommender.domain.service import ILLMService
from destination_recommender.domain.service import ISearchNearbyDestinationService
from destination_recommender.infra.logger import get_logger
from destination_recommender.infra.proto.internal.destination_recommender.v1 import destination_recommender_pb2
from destination_recommender.infra.proto.internal.destination_recommender.v1 import destination_recommender_pb2_grpc
from destination_recommender.infra.repositories import DummyUserRepository
from destination_recommender.infra.service.destination_recommender import DestinationRecommenderService
from destination_recommender.infra.service.llm_service import ClaudeLLMService
from destination_recommender.infra.service.llm_service import DummyLLMService
from destination_recommender.infra.service.search_nearby_destination import AmazonSearchNearbyDestinationService
from destination_recommender.infra.service.search_nearby_destination import DummySearchNearbyDestinationService
from destination_recommender.usecase.recommend_destination import RecommendDestinationUseCase

load_dotenv()

# Environment variables used in this file.
SEARCH_NEARBY_PROVIDER = os.getenv("SEARCH_NEARBY_PROVIDER", "dummy").lower()
LLM_PROVIDER = os.getenv("LLM_PROVIDER", "dummy").lower()
LLM_RETRY_ATTEMPTS = int(os.getenv("LLM_RETRY_ATTEMPTS", "2"))
SEARCH_RADIUS_METERS = float(os.getenv("SEARCH_RADIUS_METERS", "500"))

LOGGER = get_logger(__name__)


class DestinationRecommenderServicer(destination_recommender_pb2_grpc.DestinationRecommenderServiceServicer):
    def __init__(self, use_case: RecommendDestinationUseCase) -> None:
        self._use_case: RecommendDestinationUseCase = use_case

    def GetDestinationRecommendation(self, request, context):  # noqa: N802
        party_id: str = request.party_id
        LOGGER.info("received destination recommendation request party_id=%s", party_id)
        try:
            recommended_destinations: list[Destination] = self._use_case.recommend(party_id)
        except ValueError as exc:
            LOGGER.warning(
                "destination recommendation request rejected party_id=%s error=%s",
                party_id,
                exc,
            )
            context.abort(grpc.StatusCode.INVALID_ARGUMENT, str(exc))

        timestamp = Timestamp()
        timestamp.FromDatetime(datetime.now(UTC))
        destinations: list[destination_recommender_pb2.Destination] = [
            destination_recommender_pb2.Destination(
                rank=destination.rank,
                name=destination.name,
                latitude=destination.latitude,
                longitude=destination.longitude,
                url=destination.url,
            )
            for destination in recommended_destinations
        ]
        LOGGER.info(
            "destination recommendation completed party_id=%s destination_count=%d",
            party_id,
            len(destinations),
        )
        return destination_recommender_pb2.GetDestinationRecommendationResponse(
            destinations=destinations,
            timestamp=timestamp,
        )


def build_server() -> grpc.Server:
    LOGGER.info(
        "building destination recommender server llm_provider=%s search_provider=%s radius=%.1f retry_attempts=%d",
        LLM_PROVIDER,
        SEARCH_NEARBY_PROVIDER,
        SEARCH_RADIUS_METERS,
        LLM_RETRY_ATTEMPTS,
    )
    server = grpc.server(futures.ThreadPoolExecutor(max_workers=4))

    user_repository: IUserRepository = DummyUserRepository()
    search_nearby_destination_service = _build_search_nearby_destination_service()
    llm_service = _build_llm_service()

    destination_recommend_service: IDestinationRecommendService = DestinationRecommenderService(
        search_nearby_destination_service=search_nearby_destination_service,
        llm_service=llm_service,
        radius=SEARCH_RADIUS_METERS,
        llm_retry_attempts=LLM_RETRY_ATTEMPTS,
    )

    use_case = RecommendDestinationUseCase(user_repository, destination_recommend_service)
    destination_recommender_pb2_grpc.add_DestinationRecommenderServiceServicer_to_server(
        DestinationRecommenderServicer(use_case),
        server,
    )
    return server


def _build_search_nearby_destination_service() -> ISearchNearbyDestinationService:
    if SEARCH_NEARBY_PROVIDER == "dummy":
        LOGGER.info("using dummy search nearby destination service")
        return DummySearchNearbyDestinationService()
    if SEARCH_NEARBY_PROVIDER == "amazon":
        LOGGER.info("using amazon search nearby destination service")
        return AmazonSearchNearbyDestinationService()
    raise ValueError(f"unsupported SEARCH_NEARBY_PROVIDER: {SEARCH_NEARBY_PROVIDER}")


def _build_llm_service() -> ILLMService:
    if LLM_PROVIDER == "dummy":
        LOGGER.info("using dummy llm service")
        return DummyLLMService()
    LOGGER.info("using claude llm service provider=%s", LLM_PROVIDER)
    return ClaudeLLMService(provider=LLM_PROVIDER)

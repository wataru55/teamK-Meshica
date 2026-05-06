from concurrent import futures
from datetime import UTC
from datetime import datetime

import grpc
from google.protobuf.timestamp_pb2 import Timestamp
from internal.destination_recommender.v1 import destination_recommender_pb2
from internal.destination_recommender.v1 import destination_recommender_pb2_grpc

from destination_recommender.domain.entities import Destination
from destination_recommender.domain.repositories import IUserRepository
from destination_recommender.domain.service import IDestinationRecommendService
from destination_recommender.infra.repositories import _build_user_repository
from destination_recommender.infra.service import ClaudeLLM
from destination_recommender.infra.service import GooglePlacesNearbyDestination
from destination_recommender.infra.service.destination_recommender import DestinationRecommenderService
from destination_recommender.usecase.recommend_destination import RecommendDestinationUseCase
from destination_recommender.utils.logger import get_logger

logger = get_logger(__name__)


class DestinationRecommenderServicer(destination_recommender_pb2_grpc.DestinationRecommenderServiceServicer):
    """gRPC の推薦リクエストをユースケースへ橋渡しする"""

    def __init__(self, use_case: RecommendDestinationUseCase) -> None:
        """利用する推薦ユースケースを保持する"""
        self._use_case: RecommendDestinationUseCase = use_case

    def GetDestinationRecommendation(self, request, context):  # noqa: N802
        """推薦リクエストを処理してレスポンスを返す"""
        party_id: str = request.party_id
        start_at = request.start_at.ToDatetime(tzinfo=UTC) if request.HasField("start_at") else None
        end_at = request.end_at.ToDatetime(tzinfo=UTC) if request.HasField("end_at") else None
        price_level = request.price_level if request.price_level > 0 else None
        max_destination_count = request.max_destination_count if request.max_destination_count > 0 else None
        excluded_destination_names = [
            place_id.value.strip() for place_id in request.blacklist if place_id.value.strip()
        ]
        if (start_at is None) != (end_at is None):
            context.abort(grpc.StatusCode.INVALID_ARGUMENT, "start_at and end_at must be set together")
        if start_at is not None and end_at is not None and start_at >= end_at:
            context.abort(grpc.StatusCode.INVALID_ARGUMENT, "start_at must be earlier than end_at")
        if request.price_level < 0 or request.price_level > 4:
            context.abort(grpc.StatusCode.INVALID_ARGUMENT, "price_level must be between 1 and 4, or 0 to omit")
        if request.max_destination_count < 0:
            context.abort(
                grpc.StatusCode.INVALID_ARGUMENT, "max_destination_count must be greater than 0, or 0 to omit"
            )

        logger.info(
            f"received destination recommendation request, party_id={party_id}, "
            f"start_at={start_at}, end_at={end_at}, price_level={price_level}, "
            f"max_destination_count={max_destination_count}, "
            f"excluded_destination_count={len(excluded_destination_names)}",
        )
        try:
            recommended_destinations: list[Destination] = self._use_case.recommend(
                party_id,
                start_at=start_at,
                end_at=end_at,
                price_level=price_level,
                max_destination_count=max_destination_count,
                excluded_destination_names=excluded_destination_names,
            )
        except ValueError as exc:
            logger.warning(f"destination recommendation request rejected, party_id={party_id}, error={exc}")
            context.abort(grpc.StatusCode.INVALID_ARGUMENT, str(exc))
        except Exception as exc:
            logger.exception(f"destination recommendation request failed, party_id={party_id}, error={exc}")
            context.abort(grpc.StatusCode.INTERNAL, str(exc))

        timestamp = Timestamp()
        timestamp.FromDatetime(datetime.now(UTC))
        destinations: list[destination_recommender_pb2.Destination] = [
            destination_recommender_pb2.Destination(
                id=destination_recommender_pb2.PlaceID(value=destination.place_id),
                rank=destination.rank,
                name=destination.name,
                latitude=destination.latitude,
                longitude=destination.longitude,
                url=destination.url,
                image_url=destination.image_url,
            )
            for destination in recommended_destinations
        ]
        logger.info(
            f"destination recommendation completed, party_id={party_id}, destination_count={len(destinations)}, "
            f"start_at={start_at}, end_at={end_at}, price_level={price_level}, "
            f"max_destination_count={max_destination_count}, "
            f"excluded_destination_count={len(excluded_destination_names)}",
        )
        return destination_recommender_pb2.GetDestinationRecommendationResponse(
            destinations=destinations,
            timestamp=timestamp,
        )


def build_server(
    *,
    user_repository_provider: str,
    database_url: str | None,
    search_nearby_provider: str,
    google_maps_api_key: str | None,
    search_candidates_per_food_type: int,
    llm_provider: str,
    llm_model: str,
    llm_max_tokens: int,
    llm_timeout_seconds: int,
    search_radius_meters: float,
) -> grpc.Server:
    """目的地推薦用の gRPC サーバーを構築する"""
    logger.info(
        f"building destination recommender server, llm_provider={llm_provider}, "
        f"search_provider={search_nearby_provider}, radius={search_radius_meters}, "
        f"candidates_per_food_type={search_candidates_per_food_type}",
    )
    server = grpc.server(futures.ThreadPoolExecutor(max_workers=4))

    user_repository: IUserRepository = _build_user_repository(
        provider=user_repository_provider,
        database_url=database_url,
    )
    if search_nearby_provider != GooglePlacesNearbyDestination._DEFAULT_PROVIDER:
        raise ValueError(f"unsupported SEARCH_NEARBY_PROVIDER: {search_nearby_provider}")
    search_nearby_destination_tool = GooglePlacesNearbyDestination(
        api_key=google_maps_api_key,
        max_result_count=search_candidates_per_food_type,
    )
    if llm_provider != ClaudeLLM._DEFAULT_PROVIDER:
        raise ValueError(f"unsupported LLM_PROVIDER: {llm_provider}")
    llm = ClaudeLLM(
        provider=llm_provider,
        model=llm_model,
        max_tokens=llm_max_tokens,
        timeout_seconds=llm_timeout_seconds,
    )

    destination_recommend_service: IDestinationRecommendService = DestinationRecommenderService(
        search_nearby_destination_tool=search_nearby_destination_tool,
        llm=llm,
        radius=search_radius_meters,
    )

    use_case = RecommendDestinationUseCase(user_repository, destination_recommend_service)
    destination_recommender_pb2_grpc.add_DestinationRecommenderServiceServicer_to_server(
        DestinationRecommenderServicer(use_case),
        server,
    )
    return server

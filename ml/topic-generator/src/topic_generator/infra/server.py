from concurrent import futures

import grpc
from internal.topic_generator.v1 import topic_generator_pb2
from internal.topic_generator.v1 import topic_generator_pb2_grpc

from topic_generator.domain.entities import Topic
from topic_generator.domain.repositories import IUserRepository
from topic_generator.domain.service import ITopicGeneratorService
from topic_generator.infra.repositories import _build_user_repository
from topic_generator.infra.service.topic_generator import ClaudeLLM
from topic_generator.infra.service.topic_generator import TopicGeneratorService
from topic_generator.usecase.generate_topic import GenerateTopicUseCase
from topic_generator.utils.logger import get_logger

logger = get_logger(__name__)


class TopicGeneratorServicer(topic_generator_pb2_grpc.TopicGeneratorServiceServicer):
    """gRPC のトピック生成リクエストをユースケースへ橋渡しする"""

    def __init__(self, use_case: GenerateTopicUseCase) -> None:
        """利用するトピック生成ユースケースを保持する"""
        self._use_case = use_case

    def GenerateTopic(  # noqa: N802
        self,
        request: topic_generator_pb2.GenerateTopicRequest,
        context: grpc.ServicerContext,
    ) -> topic_generator_pb2.GenerateTopicResponse:
        """トピック生成リクエストを処理してレスポンスを返す"""
        party_id = request.party_id.strip()
        topic_count = request.topic_count
        if not party_id:
            context.abort(grpc.StatusCode.INVALID_ARGUMENT, "party_id is required")
        logger.info("received topic generation request party_id=%s topic_count=%s", party_id, topic_count)

        try:
            topics: list[Topic] = self._use_case.generate_topic(party_id, topic_count)
        except ValueError as exc:
            logger.warning(
                "topic generation request rejected party_id=%s topic_count=%s error=%s",
                party_id,
                topic_count,
                exc,
            )
            context.abort(grpc.StatusCode.INVALID_ARGUMENT, str(exc))
        except Exception as exc:
            logger.exception(
                "topic generation request failed party_id=%s topic_count=%s error=%s",
                party_id,
                topic_count,
                exc,
            )
            context.abort(grpc.StatusCode.INTERNAL, "failed to generate topics")

        response_topics = [
            topic_generator_pb2.Topic(rank=topic.rank, name=topic.name)
            for topic in sorted(topics, key=lambda item: item.rank)
        ]
        logger.info(
            "topic generation completed party_id=%s requested_topic_count=%s topic_count=%s",
            party_id,
            topic_count,
            len(response_topics),
        )
        return topic_generator_pb2.GenerateTopicResponse(topics=response_topics)


def build_servicer(
    service: ITopicGeneratorService,
    user_repository: IUserRepository,
) -> TopicGeneratorServicer:
    """gRPC servicer を組み立てる"""
    return TopicGeneratorServicer(GenerateTopicUseCase(user_repository, service))


def build_server(
    *,
    llm_provider: str,
    llm_model: str,
    llm_max_tokens: int,
    llm_timeout_seconds: int,
    max_workers: int,
    user_repository_provider: str,
    database_url: str | None = None,
) -> grpc.Server:
    """トピック生成用の gRPC サーバーを構築する"""
    if llm_provider != ClaudeLLM._DEFAULT_PROVIDER:
        raise ValueError(f"unsupported LLM_PROVIDER: {llm_provider}")

    server = grpc.server(futures.ThreadPoolExecutor(max_workers=max_workers))
    llm = ClaudeLLM(
        provider=llm_provider,
        model=llm_model,
        max_tokens=llm_max_tokens,
        timeout_seconds=llm_timeout_seconds,
    )
    user_repository = _build_user_repository(provider=user_repository_provider, database_url=database_url)
    topic_generator_pb2_grpc.add_TopicGeneratorServiceServicer_to_server(
        build_servicer(
            service=TopicGeneratorService(llm=llm),
            user_repository=user_repository,
        ),
        server,
    )
    return server

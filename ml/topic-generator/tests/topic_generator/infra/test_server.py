import grpc
import pytest
from internal.topic_generator.v1 import topic_generator_pb2

from topic_generator.domain.entities import Bio
from topic_generator.domain.entities import Topic
from topic_generator.infra.server import TopicGeneratorServicer
from topic_generator.infra.server import build_server
from topic_generator.infra.server import build_servicer
from topic_generator.usecase.generate_topic import GenerateTopicUseCase


class FakeTopicGeneratorService:
    def __init__(
        self,
        topics: list[Topic] | None = None,
        error: Exception | None = None,
    ) -> None:
        self.received_bios: list[Bio] | None = None
        self.received_topic_count: int | None = None
        self._topics = topics or []
        self._error = error

    def generate_topic(self, bios: list[Bio], topic_count: int) -> list[Topic]:
        self.received_bios = bios
        self.received_topic_count = topic_count
        if self._error is not None:
            raise self._error
        return self._topics


class FakeUserRepository:
    def __init__(self, bios: list[Bio] | None = None) -> None:
        self.received_party_id: str | None = None
        self._bios = bios or []

    def get_bios_by_party_id(self, party_id: str) -> list[Bio]:
        self.received_party_id = party_id
        return self._bios


class AbortError(Exception):
    def __init__(self, code: grpc.StatusCode, details: str) -> None:
        self.code = code
        self.details = details


class FakeContext:
    def abort(self, code: grpc.StatusCode, details: str) -> None:
        raise AbortError(code, details)


class TestBuildServicer:
    def test_builds_servicer_with_injected_service(self) -> None:
        """[正常系] 注入した service で gRPC servicer を組み立てることができる"""
        service = FakeTopicGeneratorService()
        repository = FakeUserRepository()

        servicer = build_servicer(service, repository)

        assert isinstance(servicer, TopicGeneratorServicer)


class TestTopicGeneratorServicer:
    def test_generate_topic_maps_request_and_response(self) -> None:
        """[正常系] gRPC request を usecase に渡して response に変換できる"""
        service = FakeTopicGeneratorService(
            topics=[
                Topic(rank=2, name="最近行ってよかった飲食店は？"),
                Topic(rank=1, name="普段はどのようなお仕事をしていますか？"),
            ]
        )
        repository = FakeUserRepository([Bio(text="生成AIに関心があります"), Bio(text="ランチ開拓が好きです")])
        servicer = TopicGeneratorServicer(GenerateTopicUseCase(repository, service))

        response = servicer.GenerateTopic(
            topic_generator_pb2.GenerateTopicRequest(party_id=" party-1 ", topic_count=2),
            FakeContext(),
        )

        assert repository.received_party_id == "party-1"
        assert [bio.text for bio in service.received_bios or []] == ["生成AIに関心があります", "ランチ開拓が好きです"]
        assert service.received_topic_count == 2
        assert [(topic.rank, topic.name) for topic in response.topics] == [
            (1, "普段はどのようなお仕事をしていますか？"),
            (2, "最近行ってよかった飲食店は？"),
        ]

    def test_generate_topic_aborts_invalid_argument_on_value_error(self) -> None:
        """[異常系] ValueError を INVALID_ARGUMENT に変換できる"""
        service = FakeTopicGeneratorService(error=ValueError("invalid bios"))
        repository = FakeUserRepository([Bio(text="生成AIに関心があります")])
        servicer = TopicGeneratorServicer(GenerateTopicUseCase(repository, service))

        with pytest.raises(AbortError) as exc_info:
            servicer.GenerateTopic(
                topic_generator_pb2.GenerateTopicRequest(party_id="party-1", topic_count=1),
                FakeContext(),
            )

        assert exc_info.value.code == grpc.StatusCode.INVALID_ARGUMENT
        assert exc_info.value.details == "invalid bios"

    def test_generate_topic_aborts_when_party_id_is_empty(self) -> None:
        """[異常系] party ID が空なら INVALID_ARGUMENT に変換できる"""
        service = FakeTopicGeneratorService()
        repository = FakeUserRepository([Bio(text="生成AIに関心があります")])
        servicer = TopicGeneratorServicer(GenerateTopicUseCase(repository, service))

        with pytest.raises(AbortError) as exc_info:
            servicer.GenerateTopic(
                topic_generator_pb2.GenerateTopicRequest(party_id=" ", topic_count=1),
                FakeContext(),
            )

        assert exc_info.value.code == grpc.StatusCode.INVALID_ARGUMENT
        assert exc_info.value.details == "party_id is required"
        assert repository.received_party_id is None

    def test_generate_topic_aborts_internal_on_unexpected_error(self) -> None:
        """[異常系] 想定外のエラーを INTERNAL に変換できる"""
        service = FakeTopicGeneratorService(error=RuntimeError("boom"))
        repository = FakeUserRepository([Bio(text="生成AIに関心があります")])
        servicer = TopicGeneratorServicer(GenerateTopicUseCase(repository, service))

        with pytest.raises(AbortError) as exc_info:
            servicer.GenerateTopic(
                topic_generator_pb2.GenerateTopicRequest(party_id="party-1", topic_count=1),
                FakeContext(),
            )

        assert exc_info.value.code == grpc.StatusCode.INTERNAL
        assert exc_info.value.details == "failed to generate topics"

    @pytest.mark.parametrize("topic_count", [0, 11])
    def test_generate_topic_aborts_when_topic_count_is_invalid(self, topic_count: int) -> None:
        """[異常系] topic_count が有効範囲外なら INVALID_ARGUMENT に変換できる"""
        service = FakeTopicGeneratorService()
        repository = FakeUserRepository([Bio(text="生成AIに関心があります")])
        servicer = TopicGeneratorServicer(GenerateTopicUseCase(repository, service))

        with pytest.raises(AbortError) as exc_info:
            servicer.GenerateTopic(
                topic_generator_pb2.GenerateTopicRequest(party_id="party-1", topic_count=topic_count),
                FakeContext(),
            )

        assert exc_info.value.code == grpc.StatusCode.INVALID_ARGUMENT
        assert exc_info.value.details == "topic_count must be between 1 and 10"
        assert repository.received_party_id is None
        assert service.received_bios is None


class TestBuildServer:
    def test_rejects_unsupported_llm_provider(self) -> None:
        """[異常系] 未対応の LLM provider を受け取ることができない"""
        with pytest.raises(ValueError, match="unsupported LLM_PROVIDER"):
            build_server(
                llm_provider="dummy",
                llm_model="model",
                llm_max_tokens=128,
                llm_timeout_seconds=10,
                max_workers=1,
                user_repository_provider="sqlalchemy",
                database_url="sqlite:///:memory:",
            )

    def test_builds_grpc_server(self, tmp_path) -> None:
        """[正常系] gRPC server を組み立てることができる"""
        server = build_server(
            llm_provider="anthropic",
            llm_model="claude-3-5-sonnet-latest",
            llm_max_tokens=128,
            llm_timeout_seconds=10,
            max_workers=1,
            user_repository_provider="sqlalchemy",
            database_url=f"sqlite:///{tmp_path / 'topic-generator.db'}",
        )

        assert server is not None
        assert callable(server.start)
        assert callable(server.stop)

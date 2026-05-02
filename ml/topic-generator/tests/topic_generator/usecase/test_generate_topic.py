import pytest

from topic_generator.domain.entities import Bio
from topic_generator.domain.entities import Topic
from topic_generator.usecase.generate_topic import GenerateTopicUseCase


class FakeTopicGeneratorService:
    def __init__(self, topics: list[Topic]) -> None:
        self.received_bios: list[Bio] | None = None
        self.received_topic_count: int | None = None
        self._topics = topics

    def generate_topic(self, bios: list[Bio], topic_count: int) -> list[Topic]:
        self.received_bios = bios
        self.received_topic_count = topic_count
        return self._topics


class FakeUserRepository:
    def __init__(self, bios: list[Bio]) -> None:
        self.received_party_id: str | None = None
        self._bios = bios

    def get_bios_by_party_id(self, party_id: str) -> list[Bio]:
        self.received_party_id = party_id
        return self._bios


class TestGenerateTopicUseCase:
    def test_fetches_bios_and_delegates_to_service(self) -> None:
        """[正常系] party ID から取得した bios を service に渡して topics を返すことができる"""
        bios = [Bio(text="生成AIに関心があります"), Bio(text="ランチ開拓が好きです")]
        topics = [
            Topic(rank=1, name="最近試して便利だった生成AI活用はありますか？"),
            Topic(rank=2, name="最近行ってよかった飲食店は？"),
        ]
        repository = FakeUserRepository(bios)
        service = FakeTopicGeneratorService(topics)
        use_case = GenerateTopicUseCase(repository, service)

        result = use_case.generate_topic("party-1", 2)

        assert result == topics, "service の生成結果をそのまま返すこと"
        assert repository.received_party_id == "party-1", "入力 party ID で bios を取得すること"
        assert service.received_bios == bios, "入力プロフィール文を service に渡すこと"
        assert service.received_topic_count == 2, "入力 topic_count を service に渡すこと"

    def test_rejects_empty_bios(self) -> None:
        """[異常系] party にプロフィール文がなければエラーにする"""
        topics = [Topic(rank=1, name="普段はどのようなお仕事をしていますか？")]
        repository = FakeUserRepository([])
        service = FakeTopicGeneratorService(topics)
        use_case = GenerateTopicUseCase(repository, service)

        with pytest.raises(ValueError, match="bios are not found"):
            use_case.generate_topic("party-1", 1)
        assert service.received_bios is None, "bios がなければ service は呼ばないこと"

    @pytest.mark.parametrize("topic_count", [0, 11])
    def test_rejects_invalid_topic_count(self, topic_count: int) -> None:
        """[異常系] topic_count が有効範囲外ならエラーにする"""
        topics = [Topic(rank=1, name="普段はどのようなお仕事をしていますか？")]
        repository = FakeUserRepository([Bio(text="生成AIに関心があります")])
        service = FakeTopicGeneratorService(topics)
        use_case = GenerateTopicUseCase(repository, service)

        with pytest.raises(ValueError, match="topic_count must be between 1 and 10"):
            use_case.generate_topic("party-1", topic_count)
        assert repository.received_party_id is None, "topic_count が不正なら bios を取得しないこと"
        assert service.received_bios is None, "topic_count が不正なら service は呼ばないこと"

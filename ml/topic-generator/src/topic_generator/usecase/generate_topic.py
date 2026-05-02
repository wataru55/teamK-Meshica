from topic_generator.domain.entities import Topic
from topic_generator.domain.repositories import IUserRepository
from topic_generator.domain.service import ITopicGeneratorService
from topic_generator.domain.topic_count import validate_topic_count


class GenerateTopicUseCase:
    """プロフィール文取得とトピック生成を調停する"""

    def __init__(
        self,
        user_repository: IUserRepository,
        service: ITopicGeneratorService,
    ) -> None:
        """リポジトリと生成サービスでユースケースを初期化する"""
        self._user_repository = user_repository
        self._service = service

    def generate_topic(self, party_id: str, topic_count: int) -> list[Topic]:
        """指定パーティに属するユーザーのプロフィール文からトピックを生成する"""
        validate_topic_count(topic_count)
        bios = self._user_repository.get_bios_by_party_id(party_id)
        if not bios:
            raise ValueError("bios are not found")
        return self._service.generate_topic(bios, topic_count)

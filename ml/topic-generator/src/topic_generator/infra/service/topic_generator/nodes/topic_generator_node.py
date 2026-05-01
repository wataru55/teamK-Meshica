from pydantic import BaseModel
from pydantic import Field

from topic_generator.domain.entities import Bio
from topic_generator.domain.entities import Topic
from topic_generator.infra.service.topic_generator.state import GenerateTopicState
from topic_generator.infra.service.topic_generator.tools.llm.interface import ILLM
from topic_generator.utils.logger import get_logger

logger = get_logger(__name__)


class GeneratedTopic(BaseModel):
    """生成されたトピックを表す"""

    name: str = Field(min_length=1, max_length=20)
    rank: int = Field(ge=1)


class GeneratedTopics(BaseModel):
    """生成されたトピック一覧を表す"""

    topics: list[GeneratedTopic] = Field(min_length=1, max_length=5)
    reason: str = ""


class TopicGeneratorNode:
    """トピックジェネレーターのnodeを表す"""

    _DEFAULT_PROMPT_TEMPLATE = (
        "あなたはシャッフルランチの会話を始めやすくする話題生成エージェントです。\n"
        "参加者のプロフィール文をもとに、全員が答えやすい日本語の会話トピックを3件生成してください。\n"
        "生成されたトピックはトピック名・順位・理由を含むJSON形式で返答してください。\n"
        "## 考慮事項\n"
        "- 参加者は株式会社サイバーエージェントとその関連会社の社員で、社内事情にはある程度精通しています\n"
        "- 初対面でも話しやすい、ランチ中に自然に使える話題を優先してください。\n"
        "- オフィスは渋谷にあるので、渋谷周辺の飲食店やお店については詳しく知っている可能性が高いです。\n"
        "- シャッフルランチのメンバーは学習意欲が高く、最先端のトピックやビジネスに関する話題を"
        "好む傾向があります (生成AI、IPビジネスなど)\n"
        "- 話しやすいように、できるだけカジュアルな言葉で生成してください。\n"
        "## 例\n"
        "- 普段はどのようなお仕事をしてますか？\n"
        "- 最近行ってよかった飲食店は？\n"
        "- おすすめの生成AI活用法を教えて！\n"
        "## プロフィール一覧\n"
        "{bios}"
    )
    _DEFAULT_FALLBACK_TOPICS = [
        Topic(rank=1, name="普段はどのようなお仕事をしていますか？"),
        Topic(rank=2, name="最近行ってよかった飲食店は？"),
        Topic(rank=3, name="おすすめの生成AI活用法を教えて！"),
    ]

    def __init__(self, llm: ILLM) -> None:
        """トピックジェネレーターに使うLLMを初期化する"""
        self._llm = llm

    def _build_prompt(self, bios: list[Bio]) -> str:
        """LLM に渡すトピック生成プロンプトを組み立てる"""
        bio_lines = "\n".join(f"- {bio.text}" for bio in bios) if bios else "- プロフィールなし"
        return self._DEFAULT_PROMPT_TEMPLATE.format(bios=bio_lines)

    def _to_topics(self, generated: GeneratedTopics) -> list[Topic]:
        """LLM の構造化出力をドメインエンティティへ変換する"""
        topics = [
            Topic(rank=item.rank, name=item.name.strip())
            for item in sorted(generated.topics, key=lambda topic: topic.rank)
        ]
        if not topics:
            raise ValueError("generated topics must be non-empty")
        return topics

    def run(self, state: GenerateTopicState) -> GenerateTopicState:
        """トピックジェネレーターを実行してトピックを生成する"""
        try:
            prompt = self._build_prompt(state["bios"])
            generated_topics = self._llm.invoke_structured(
                prompt=prompt,
                schema=GeneratedTopics,
            )
            topics = self._to_topics(generated_topics)
        except Exception as exc:
            topics = self._DEFAULT_FALLBACK_TOPICS
            logger.warning(
                "topic generation fallback triggered bio_count=%s error=%s",
                len(state["bios"]),
                exc,
            )
        return {"bios": state["bios"], "topics": topics}

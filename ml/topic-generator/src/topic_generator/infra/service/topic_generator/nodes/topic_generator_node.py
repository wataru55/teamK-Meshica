import random

from pydantic import BaseModel
from pydantic import Field

from topic_generator.domain.entities import Bio
from topic_generator.domain.entities import Topic
from topic_generator.domain.topic_count import MAX_TOPIC_COUNT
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

    topics: list[GeneratedTopic] = Field(min_length=1, max_length=MAX_TOPIC_COUNT)
    reason: str = ""


class TopicGeneratorNode:
    """トピックジェネレーターのnodeを表す"""

    _DEFAULT_PROMPT_TEMPLATE = (
        "あなたはシャッフルランチの会話を始めやすくする話題生成エージェントです。\n"
        "参加者のプロフィール文をもとに、全員が答えやすい日本語の会話トピックを{topic_count}件生成してください。\n"
        "生成されたトピックはトピック名・順位・理由を含むJSON形式で返答してください。\n"
        "topics は必ず {topic_count} 件にしてください。\n"
        "rank は 1 から {topic_count} まで重複なく付けてください。\n"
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
    _FALLBACK_TOPIC_NAMES = (
        "普段はどのようなお仕事をしていますか？",
        "最近行ってよかった飲食店は？",
        "おすすめの生成AI活用法を教えて！",
        "最近ハマっていることは？",
        "休日はどのように過ごしていますか？",
        "最近見て面白かったコンテンツは？",
        "仕事で最近学んだことは？",
        "渋谷周辺で気になっているお店は？",
        "チームや部署で最近流行っていることは？",
        "今年挑戦してみたいことは？",
        "最近試してよかった便利ツールは？",
        "ランチでよく行くエリアは？",
        "最近学びたいと思っていることは？",
        "仕事中のちょっとした息抜きは？",
        "最近印象に残ったニュースは？",
        "旅行してみたい場所は？",
        "今年買ってよかったものは？",
        "最近おすすめしたい本や記事は？",
        "チームでやってみたい取り組みは？",
        "社内で気になっている制度やイベントは？",
    )

    def __init__(self, llm: ILLM) -> None:
        """トピックジェネレーターに使うLLMを初期化する"""
        self._llm = llm

    def _build_prompt(self, bios: list[Bio], topic_count: int) -> str:
        """LLM に渡すトピック生成プロンプトを組み立てる"""
        bio_lines = "\n".join(f"- {bio.text}" for bio in bios) if bios else "- プロフィールなし"
        return self._DEFAULT_PROMPT_TEMPLATE.format(bios=bio_lines, topic_count=topic_count)

    def _to_topics(self, generated: GeneratedTopics, topic_count: int) -> list[Topic]:
        """LLM の構造化出力をドメインエンティティへ変換する"""
        topics = [
            Topic(rank=item.rank, name=item.name.strip())
            for item in sorted(generated.topics, key=lambda topic: topic.rank)
        ]
        if len(topics) < topic_count:
            raise ValueError("generated topics are fewer than requested topic_count")
        return topics[:topic_count]

    def _build_fallback_topics(self, topic_count: int) -> list[Topic]:
        """fallback 候補から指定件数をランダムに選んで rank を付ける"""
        topic_names = random.sample(self._FALLBACK_TOPIC_NAMES, k=topic_count)
        return [Topic(rank=rank, name=name) for rank, name in enumerate(topic_names, start=1)]

    def run(self, state: GenerateTopicState) -> GenerateTopicState:
        """トピックジェネレーターを実行してトピックを生成する"""
        topic_count = state["topic_count"]
        try:
            prompt = self._build_prompt(state["bios"], topic_count)
            generated_topics = self._llm.invoke_structured(
                prompt=prompt,
                schema=GeneratedTopics,
            )
            topics = self._to_topics(generated_topics, topic_count)
        except Exception as exc:
            topics = self._build_fallback_topics(topic_count)
            logger.warning(
                "topic generation fallback triggered bio_count=%s topic_count=%s error=%s",
                len(state["bios"]),
                topic_count,
                exc,
            )
        return {"bios": state["bios"], "topic_count": topic_count, "topics": topics}

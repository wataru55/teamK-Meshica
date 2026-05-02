from typing import Any
from typing import cast

from langgraph.graph import END
from langgraph.graph import START
from langgraph.graph import StateGraph

from topic_generator.domain.entities import Bio
from topic_generator.domain.entities import Topic
from topic_generator.domain.service import ITopicGeneratorService
from topic_generator.infra.service.topic_generator.nodes import TopicGeneratorNode
from topic_generator.infra.service.topic_generator.state import GenerateTopicState
from topic_generator.infra.service.topic_generator.tools.llm.interface import ILLM


def build_generate_topic_graph(
    *,
    topic_generator_node: TopicGeneratorNode,
):
    """トピックジェネレーターのグラフを構築する"""
    builder = StateGraph(cast(Any, GenerateTopicState))
    builder.add_node("topic_generator", topic_generator_node.run)
    builder.add_edge(START, "topic_generator")
    builder.add_edge("topic_generator", END)
    return builder.compile()


class TopicGeneratorService(ITopicGeneratorService):
    """トピックジェネレーターのService"""

    def __init__(self, llm: ILLM) -> None:
        """トピックジェネレーターのServiceに必要な依存を初期化する

        Parameters
        ----------
        llm: ILLM
            Claude LLMを利用してトピックを生成するtool
        """
        self._graph = build_generate_topic_graph(
            topic_generator_node=TopicGeneratorNode(llm=llm),
        )

    def generate_topic(self, bios: list[Bio], topic_count: int) -> list[Topic]:
        """トピックジェネレーターを実行してトピックを生成する"""
        result = self._graph.invoke({"bios": bios, "topic_count": topic_count, "topics": []})
        return result["topics"]

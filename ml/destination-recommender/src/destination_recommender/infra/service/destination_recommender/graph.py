from __future__ import annotations

from collections.abc import Callable
from datetime import datetime
from typing import Any
from typing import cast

from langgraph.graph import END
from langgraph.graph import START
from langgraph.graph import StateGraph
from langgraph.types import Send

from destination_recommender.domain.entities import Destination
from destination_recommender.domain.entities import User
from destination_recommender.domain.service import IDestinationRecommendService
from destination_recommender.infra.service.destination_recommender.nodes import DestinationCandidatesDedupeNode
from destination_recommender.infra.service.destination_recommender.nodes import DestinationCenterNode
from destination_recommender.infra.service.destination_recommender.nodes import DestinationRankerNode
from destination_recommender.infra.service.destination_recommender.nodes import DestinationTypeSelectorNode
from destination_recommender.infra.service.destination_recommender.nodes import ExcludedDestinationFilterNode
from destination_recommender.infra.service.destination_recommender.nodes import SearchNearbyNode
from destination_recommender.infra.service.destination_recommender.state import SearchNearbyDestinationState
from destination_recommender.infra.service.destination_recommender.tools.llm import ILLM
from destination_recommender.infra.service.destination_recommender.tools.search_nearby import ISearchNearby
from destination_recommender.utils.logger import get_logger

logger = get_logger(__name__)


def build_search_nearby_destination_graph(
    *,
    center_node: DestinationCenterNode,
    type_selector_node: DestinationTypeSelectorNode,
    search_nearby_node: SearchNearbyNode,
    excluded_destination_filter_node: ExcludedDestinationFilterNode,
    dedupe_node: DestinationCandidatesDedupeNode,
    ranker_node: DestinationRankerNode,
):
    """近傍目的地推薦のグラフを構築する

    Parameters
    ----------
    center_node: DestinationCenterNode
        パーティメンバーの座標の中心点を計算するノード
    type_selector_node: DestinationTypeSelectorNode
        LLMを使い、ユーザー情報から検索に使うキーワード（food type）を選択するノード
        出力は使用するSearch Nearby APIのプロバイダーに対応したfood type（のリスト）
    search_nearby_node: SearchNearbyNode
        Search Nearby APIを使い、特定座標の目的地を検索するノード
    excluded_destination_filter_node: ExcludedDestinationFilterNode
        除外指定された目的地を検索結果から取り除くノード
    dedupe_node: DestinationCandidatesDedupeNode
        検索結果の重複排除を担当するノード
    ranker_node: DestinationRankerNode
        LLMを使い、目的地の候補一覧を順位付けするノード
        出力は順位付けされた目的地のリスト

    Returns
    -------
    StateGraph
        目的地レコメンドエージェントの実行グラフ
    """

    def parallel_search_nearby(state: SearchNearbyDestinationState) -> list[Send]:
        return [
            Send(
                "search_nearby",
                {
                    "party_id": state["party_id"],
                    "start_at": state["start_at"],
                    "end_at": state["end_at"],
                    "price_level": state["price_level"],
                    "excluded_destination_names": state["excluded_destination_names"],
                    "center_latitude": state["center_latitude"],
                    "center_longitude": state["center_longitude"],
                    "food_type": food_type,
                },
            )
            for food_type in state["include_food_types"]
        ]

    builder = StateGraph(cast(Any, SearchNearbyDestinationState))
    builder.add_node("center", center_node.run)
    builder.add_node("type_selector", type_selector_node.run)
    builder.add_node("search_nearby", search_nearby_node.run)
    builder.add_node("excluded_destination_filter", excluded_destination_filter_node.run)
    builder.add_node("dedupe", dedupe_node.run)
    builder.add_node("ranker", ranker_node.run)

    builder.add_edge(START, "center")
    builder.add_edge("center", "type_selector")
    builder.add_conditional_edges("type_selector", parallel_search_nearby, ["search_nearby"])
    builder.add_edge(["search_nearby"], "excluded_destination_filter")
    builder.add_edge("excluded_destination_filter", "dedupe")
    builder.add_edge("dedupe", "ranker")
    builder.add_edge("ranker", END)

    return builder.compile()


class DestinationRecommenderService(IDestinationRecommendService):
    """目的地のレコメンドを行うService"""

    _DEFAULT_RADIUS: float = 800

    def __init__(
        self,
        search_nearby_destination_tool: ISearchNearby,
        llm: ILLM,
        radius: float = _DEFAULT_RADIUS,
    ) -> None:
        """目的地レコメンドServiceに必要な依存を初期化する

        Parameters
        ----------
        search_nearby_destination_tool: ISearchNearby
            Google Places API Nearby Searchを利用して近傍の目的地を検索するtool
        llm: ILLM
            Claude LLMを利用して目的地のレコメンドを行うtool
        radius: float
            Google Places API Nearby Searchの半径(メートル)
        """
        resolve_photo_url = getattr(search_nearby_destination_tool, "resolve_photo_url", None)
        self._resolve_photo_url: Callable[[str], str] | None = (
            cast(Callable[[str], str], resolve_photo_url) if callable(resolve_photo_url) else None
        )
        self._graph = build_search_nearby_destination_graph(
            center_node=DestinationCenterNode(),
            type_selector_node=DestinationTypeSelectorNode(llm=llm),
            search_nearby_node=SearchNearbyNode(
                search_nearby=search_nearby_destination_tool,
                radius=radius,
            ),
            excluded_destination_filter_node=ExcludedDestinationFilterNode(),
            dedupe_node=DestinationCandidatesDedupeNode(),
            ranker_node=DestinationRankerNode(llm=llm),
        )

    def _copy_destination_with_image_url(self, destination: Destination, image_url: str) -> Destination:
        """画像 URL だけを更新した目的地オブジェクトを作る"""
        return Destination(
            rank=destination.rank,
            name=destination.name,
            latitude=destination.latitude,
            longitude=destination.longitude,
            url=destination.url,
            opening_hours=destination.opening_hours,
            rating=destination.rating,
            rating_count=destination.rating_count,
            review=destination.review,
            place_id=destination.place_id,
            image_url=image_url,
            photo_name=destination.photo_name,
        )

    def _resolve_destination_image_urls(self, destinations: list[Destination]) -> list[Destination]:
        """最終推薦結果の photo resource name から画像 URL を解決する"""
        if self._resolve_photo_url is None:
            return destinations

        resolved_destinations: list[Destination] = []
        for destination in destinations:
            image_url = destination.image_url
            if not image_url and destination.photo_name:
                image_url = self._resolve_photo_url(destination.photo_name)
            resolved_destinations.append(self._copy_destination_with_image_url(destination, image_url))
        return resolved_destinations

    def recommend(
        self,
        party_id: str,
        users: list[User],
        start_at: datetime | None = None,
        end_at: datetime | None = None,
        price_level: int | None = None,
        max_destination_count: int | None = None,
        excluded_destination_names: list[str] | None = None,
    ) -> list[Destination]:
        """エージェントを実行して目的地のレコメンドを行う

        Parameters
        ----------
        users: list[User]
            パーティのユーザー一覧
        start_at: datetime | None
            目的地を訪れる開始時刻
        end_at: datetime | None
            目的地を出る終了時刻
        price_level: int | None
            パーティが支払う価格帯
            Google Places APIの場合は0: 無料, 1: 安い, 2: 普通, 3: 高い, 4: 最上級となる
        max_destination_count: int | None
            レコメンドする目的地の最大数
            検索対象となる目的地の数が少なかった場合は、この数を下回る可能性がある
        excluded_destination_names: list[str] | None
            推薦候補から除外する目的地名
        Returns
        -------
        list[Destination]
            Destinationオブジェクトのリスト
        """
        logger.info(
            f"DestinationRecommenderService.recommend: party_id={party_id}, len(users)={len(users)}, "
            f"start_at={start_at}, end_at={end_at}, price_level={price_level}, "
            f"max_destination_count={max_destination_count}, "
            f"excluded_destination_count={len(excluded_destination_names or [])}",
        )
        result = self._graph.invoke(
            {
                "party_id": party_id,
                "users": users,
                "start_at": start_at,
                "end_at": end_at,
                "price_level": price_level,
                "max_destination_count": max_destination_count,
                "excluded_destination_names": excluded_destination_names or [],
                "center_latitude": None,
                "center_longitude": None,
                "include_food_types": [],
                "food_type": None,
                "candidates": [],
                "destinations": [],
            }
        )
        logger.info(
            f"DestinationRecommenderService.recommend completed: party_id={party_id}, "
            f"len(destinations)={len(result['destinations'])}",
        )
        return self._resolve_destination_image_urls(result["destinations"])

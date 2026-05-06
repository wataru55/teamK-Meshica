from __future__ import annotations

from pydantic import BaseModel
from pydantic import Field

from destination_recommender.domain.entities import Destination
from destination_recommender.domain.entities import User
from destination_recommender.infra.service.destination_recommender.state import SearchNearbyDestinationState
from destination_recommender.infra.service.destination_recommender.state import SearchNearbyDestinationStateUpdate
from destination_recommender.infra.service.destination_recommender.tools.llm import ILLM
from destination_recommender.utils.logger import get_logger

logger = get_logger(__name__)


class RankedDestination(BaseModel):
    """順位付きの目的地名を表す"""

    name: str
    rank: int


class DestinationRanking(BaseModel):
    """目的地ランキング結果を表す"""

    ranked_destinations: list[RankedDestination] = Field(default_factory=list)
    reason: str = ""


class DestinationRankerNode:
    """LLM を使って候補目的地を順位付けする node を表す"""

    _DEFAULT_RANKING_PROMPT_TEMPLATE = (
        "You are ranking lunch destinations for a group.\n"
        "Return JSON with keys ranked_destinations (list of {{name, rank}}) and reason (str).\n"
        "Use the candidate names exactly as provided.\n"
        "Consider each candidate's rating, review volume, review summary, and business hours when ranking.\n"
        "Strongly prefer non-chain restaurants and avoid major chain restaurants "
        "unless there are no strong alternatives.\n"
        "Users:\n{bios}\n"
        "Candidates:\n{candidates}"
    )

    def __init__(self, llm: ILLM) -> None:
        """ランキングに使う LLM を保持する"""
        self._llm = llm

    def _build_candidate_summary(self, candidate: Destination) -> str:
        """候補 1 件をランキング用の要約文字列へ変換する"""
        summary_parts = [f"name={candidate.name}"]
        if candidate.rating is not None:
            summary_parts.append(f"rating={candidate.rating:.1f}")
        if candidate.rating_count is not None:
            summary_parts.append(f"rating_count={candidate.rating_count}")
        if candidate.review:
            summary_parts.append(f"review={candidate.review}")
        if candidate.opening_hours:
            summary_parts.append(f"opening_hours_count={len(candidate.opening_hours)}")
        return " | ".join(summary_parts)

    def _build_ranking_prompt(
        self,
        users: list[User],
        candidates: list[Destination],
    ) -> str:
        """ランキング用のプロンプトを組み立てる"""
        bios = "\n".join(f"- {user.id}: {user.bio}" for user in users)
        candidate_summaries = "\n".join(f"- {self._build_candidate_summary(candidate)}" for candidate in candidates)
        return self._DEFAULT_RANKING_PROMPT_TEMPLATE.format(
            bios=bios,
            candidates=candidate_summaries,
        )

    def _apply_ranking(
        self,
        candidates: list[Destination],
        ranking: DestinationRanking,
    ) -> list[Destination]:
        """LLM のランキング結果を目的地一覧へ反映する"""
        logger.debug(f"applying llm ranking, candidate_count={len(candidates)}")
        destination_by_name = {candidate.name: candidate for candidate in candidates}
        ranked_destinations: list[Destination] = []
        seen_names: set[str] = set()

        for ranked in sorted(ranking.ranked_destinations, key=lambda item: item.rank):
            destination = destination_by_name.get(ranked.name)
            if destination is None or destination.name in seen_names:
                continue
            ranked_destinations.append(
                Destination(
                    rank=len(ranked_destinations) + 1,
                    name=destination.name,
                    latitude=destination.latitude,
                    longitude=destination.longitude,
                    url=destination.url,
                    opening_hours=destination.opening_hours,
                    rating=destination.rating,
                    rating_count=destination.rating_count,
                    review=destination.review,
                    place_id=destination.place_id,
                    image_url=destination.image_url,
                    photo_name=destination.photo_name,
                )
            )
            seen_names.add(destination.name)

        for candidate in candidates:
            if candidate.name in seen_names:
                continue
            ranked_destinations.append(
                Destination(
                    rank=len(ranked_destinations) + 1,
                    name=candidate.name,
                    latitude=candidate.latitude,
                    longitude=candidate.longitude,
                    url=candidate.url,
                    opening_hours=candidate.opening_hours,
                    rating=candidate.rating,
                    rating_count=candidate.rating_count,
                    review=candidate.review,
                    place_id=candidate.place_id,
                    image_url=candidate.image_url,
                    photo_name=candidate.photo_name,
                )
            )
            seen_names.add(candidate.name)

        return ranked_destinations

    def rank(
        self,
        users: list[User],
        candidates: list[Destination],
    ) -> list[Destination]:
        """候補一覧を LLM で順位付けする"""
        prompt = self._build_ranking_prompt(users, candidates)
        ranking = self._llm.invoke_structured(
            prompt=prompt,
            schema=DestinationRanking,
            users=users,
            candidates=candidates,
        )
        return self._apply_ranking(candidates, ranking)

    def _build_fallback_destinations(self, candidates: list[Destination]) -> list[Destination]:
        """LLM 失敗時は検索結果順で目的地を返す"""
        return [
            Destination(
                rank=rank,
                name=candidate.name,
                latitude=candidate.latitude,
                longitude=candidate.longitude,
                url=candidate.url,
                opening_hours=candidate.opening_hours,
                rating=candidate.rating,
                rating_count=candidate.rating_count,
                review=candidate.review,
                place_id=candidate.place_id,
                image_url=candidate.image_url,
                photo_name=candidate.photo_name,
            )
            for rank, candidate in enumerate(candidates, start=1)
        ]

    def run(self, state: SearchNearbyDestinationState) -> SearchNearbyDestinationStateUpdate:
        """候補一覧を順位付けする"""
        candidates = state["candidates"]
        if not candidates:
            return {"destinations": []}
        try:
            destinations = self.rank(
                state["users"],
                candidates,
            )
        except Exception as exc:
            destinations = self._build_fallback_destinations(candidates)
            logger.warning(
                "DestinationRankerNode fallback triggered party_id=%s candidate_count=%s error=%s",
                state["party_id"],
                len(candidates),
                exc,
            )
        max_destination_count = state["max_destination_count"]
        if max_destination_count is not None:
            destinations = destinations[:max_destination_count]
        logger.info(
            f"DestinationRankerNode completed: party_id={state['party_id']}, len(destinations)={len(destinations)}, "
            f"destinations[0].name={destinations[0].name}"
        )
        return {"destinations": destinations}

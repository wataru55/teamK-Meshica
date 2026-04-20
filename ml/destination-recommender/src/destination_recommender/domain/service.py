from typing import Protocol

from destination_recommender.domain.entities import Destination
from destination_recommender.domain.entities import User


class ISearchNearbyDestinationService(Protocol):
    def search_nearby(self, latitude: float, longitude: float, radius: float, **kwargs) -> list[Destination]:
        """Search nearby destinations."""
        raise NotImplementedError


class ILLMService(Protocol):
    def generate(self, prompt: str, **kwargs) -> str:
        """Generate text using LLM."""
        raise NotImplementedError


class IDestinationRecommendService(Protocol):
    def recommend(self, users: list[User]) -> list[Destination]:
        """Recommend destinations."""
        raise NotImplementedError

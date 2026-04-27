from typing import Protocol

from destination_recommender.domain.entities import Destination


class ISearchNearby(Protocol):
    def search_nearby(
        self,
        center_latitude: float,
        center_longitude: float,
        radius_meters: float,
        **kwargs,
    ) -> list[Destination]:
        raise NotImplementedError

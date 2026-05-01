from __future__ import annotations

from collections import defaultdict
from collections.abc import Callable
from collections.abc import Iterable
from collections.abc import Mapping
from collections.abc import Sequence
from datetime import datetime
from datetime import timedelta

from geoalchemy2.functions import ST_DWithin
from geoalchemy2.functions import ST_GeogFromText
from geoalchemy2.shape import to_shape
from sqlalchemy import and_
from sqlalchemy import select
from sqlalchemy.orm import Session
from sqlalchemy.orm import aliased

from matching.domain.model.calc_distance import CalcDistance
from matching.domain.model.location import Location
from matching.domain.model.region import Region
from matching.domain.model.region import RegionId
from matching.domain.model.user import User
from matching.domain.model.user_id import UserId
from matching.domain.repository.user_repository import UserRepository
from matching.infrastructure.repository._orm import PartiesTable
from matching.infrastructure.repository._orm import PartyMembershipsTable
from matching.infrastructure.repository._orm import UsersTable

_ENCOUNTER_LOOKBACK_DAYS = 365
_COUNTED_PARTY_STATUSES = ("active", "archive")


class PostgresUserRepository(UserRepository):
    def __init__(self, session_factory: Callable[[], Session]) -> None:
        self._session_factory = session_factory

    def find_in_regions(
        self,
        user_ids: Sequence[UserId],
        regions: Sequence[Region],
        as_of: datetime,
    ) -> Mapping[UserId, User]:
        if not user_ids:
            return {}

        id_values = [str(uid.value) for uid in user_ids]
        location_by_user: dict[UserId, Location] = {}
        best_by_user: dict[UserId, tuple[RegionId, float]] = {}

        with self._session_factory() as session:
            for region in regions:
                rows = self._fetch_within_region(session, id_values, region)
                self._merge_region_rows(rows, region, location_by_user, best_by_user)

            in_region_ids = [str(uid.value) for uid in location_by_user]
            encounters = self._fetch_encounters(session, in_region_ids, as_of) if in_region_ids else {}

        return self._build_users(location_by_user, best_by_user, encounters)

    @staticmethod
    def _fetch_within_region(
        session: Session,
        id_values: list[str],
        region: Region,
    ) -> Sequence[UsersTable]:
        center = ST_GeogFromText(_to_geog_wkt(region.center))
        stmt = (
            select(UsersTable)
            .where(UsersTable.id.in_(id_values))
            .where(UsersTable.location.is_not(None))
            .where(ST_DWithin(UsersTable.location, center, region.radius_meters))
        )
        return session.execute(stmt).scalars().all()

    @staticmethod
    def _merge_region_rows(
        rows: Sequence[UsersTable],
        region: Region,
        location_by_user: dict[UserId, Location],
        best_by_user: dict[UserId, tuple[RegionId, float]],
    ) -> None:
        for row in rows:
            uid = UserId(str(row.id))
            point = to_shape(row.location)
            location = Location(latitude=point.y, longitude=point.x)
            if uid not in location_by_user:
                location_by_user[uid] = location
            distance = CalcDistance.haversine_meters(region.center, location)
            existing = best_by_user.get(uid)
            if existing is None or distance < existing[1]:
                best_by_user[uid] = (region.region_id, distance)

    @staticmethod
    def _fetch_encounters(
        session: Session,
        in_region_ids: list[str],
        as_of: datetime,
    ) -> Mapping[UserId, Mapping[UserId, tuple[datetime, ...]]]:
        """対象 user 群の `party_memberships` 自己 JOIN で過去同席を取る。

        戻り値は `{user_a: {user_b: (occurred_at, ...)}}`。a→b と b→a の両方向で同じ件数が入る。
        DB 側 WHERE で 1 年分に絞るが、最終的な減衰判定は `EncounterPolicy.weight` 側で行う。
        """
        if not in_region_ids:
            return {}
        cutoff = as_of - timedelta(days=_ENCOUNTER_LOOKBACK_DAYS)
        pm_a = aliased(PartyMembershipsTable, name="pm_a")
        pm_b = aliased(PartyMembershipsTable, name="pm_b")
        stmt = (
            select(
                pm_a.user_id.label("user_a"),
                pm_b.user_id.label("user_b"),
                PartiesTable.created_at.label("occurred_at"),
            )
            .join(
                pm_b,
                and_(pm_a.party_id == pm_b.party_id, pm_a.user_id != pm_b.user_id),
            )
            .join(PartiesTable, PartiesTable.id == pm_a.party_id)
            .where(pm_a.user_id.in_(in_region_ids))
            .where(pm_b.user_id.in_(in_region_ids))
            .where(PartiesTable.status.in_(_COUNTED_PARTY_STATUSES))
            .where(PartiesTable.created_at >= cutoff)
        )
        rows = session.execute(stmt).all()
        return _aggregate_encounters(rows)

    @staticmethod
    def _build_users(
        location_by_user: Mapping[UserId, Location],
        best_by_user: Mapping[UserId, tuple[RegionId, float]],
        encounters: Mapping[UserId, Mapping[UserId, tuple[datetime, ...]]],
    ) -> dict[UserId, User]:
        users: dict[UserId, User] = {}
        for uid, location in location_by_user.items():
            region_id, _ = best_by_user[uid]
            users[uid] = User(
                user_id=uid,
                location=location,
                region_id=region_id,
                encounters_with=encounters.get(uid, {}),
            )
        return users


def _aggregate_encounters(
    rows: Iterable[tuple[str, str, datetime]],
) -> Mapping[UserId, Mapping[UserId, tuple[datetime, ...]]]:
    """SQL の (user_a, user_b, occurred_at) 行群を `{a: {b: (ts, ...)}}` に畳み込む。"""
    bucket: dict[UserId, dict[UserId, list[datetime]]] = defaultdict(lambda: defaultdict(list))
    for user_a, user_b, occurred_at in rows:
        bucket[UserId(str(user_a))][UserId(str(user_b))].append(occurred_at)
    return {a: {b: tuple(sorted(ts_list)) for b, ts_list in peers.items()} for a, peers in bucket.items()}


def _to_geog_wkt(location: Location) -> str:
    """`Location` を `ST_GeogFromText` に渡す WKT 文字列に変換する (SRID 4326 = WGS84)."""
    return f"SRID=4326;POINT({location.longitude} {location.latitude})"

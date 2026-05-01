from __future__ import annotations

from collections.abc import Mapping
from collections.abc import Sequence
from dataclasses import dataclass
from dataclasses import field

from matching.domain.model.buddy import Buddy
from matching.domain.model.buddy import BuddyId
from matching.domain.model.user import User
from matching.domain.model.user_id import UserId


@dataclass(frozen=True, slots=True)
class ClassifiedUsers:
    valid_users: dict[UserId, User] = field(default_factory=dict)
    valid_single_user_ids: set[UserId] = field(default_factory=set)
    valid_buddies: list[Buddy] = field(default_factory=list)
    invalid_user_ids: list[UserId] = field(default_factory=list)
    invalid_buddy_ids: list[BuddyId] = field(default_factory=list)

    @classmethod
    def build(
        cls,
        user_ids: Sequence[UserId],
        buddies: Sequence[Buddy],
        users: Mapping[UserId, User],
    ) -> ClassifiedUsers:
        valid_users: dict[UserId, User] = {}
        valid_single_user_ids: set[UserId] = set()
        invalid_user_ids: list[UserId] = []

        for uid in user_ids:
            user = users.get(uid)
            if user is None:
                invalid_user_ids.append(uid)
                continue
            valid_users[uid] = user
            valid_single_user_ids.add(uid)

        valid_buddies: list[Buddy] = []
        invalid_buddy_ids: list[BuddyId] = []

        for buddy in buddies:
            buddy_member_users = buddy.resolve_users(users)
            if buddy_member_users is None:
                invalid_buddy_ids.append(buddy.buddy_id)
                continue
            valid_buddies.append(buddy)
            for member_user in buddy_member_users:
                valid_users[member_user.user_id] = member_user

        return cls(
            valid_users=valid_users,
            valid_single_user_ids=valid_single_user_ids,
            valid_buddies=valid_buddies,
            invalid_user_ids=invalid_user_ids,
            invalid_buddy_ids=invalid_buddy_ids,
        )

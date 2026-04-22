from google.protobuf.internal import containers as _containers
from google.protobuf import descriptor as _descriptor
from google.protobuf import message as _message
from collections.abc import Iterable as _Iterable, Mapping as _Mapping
from typing import ClassVar as _ClassVar, Optional as _Optional, Union as _Union

DESCRIPTOR: _descriptor.FileDescriptor

class CreateMatchesRequest(_message.Message):
    __slots__ = ("user_ids", "buddy_groups")
    USER_IDS_FIELD_NUMBER: _ClassVar[int]
    BUDDY_GROUPS_FIELD_NUMBER: _ClassVar[int]
    user_ids: _containers.RepeatedScalarFieldContainer[str]
    buddy_groups: _containers.RepeatedCompositeFieldContainer[BuddyGroup]
    def __init__(self, user_ids: _Optional[_Iterable[str]] = ..., buddy_groups: _Optional[_Iterable[_Union[BuddyGroup, _Mapping]]] = ...) -> None: ...

class BuddyGroup(_message.Message):
    __slots__ = ("buddy_id", "user_ids")
    BUDDY_ID_FIELD_NUMBER: _ClassVar[int]
    USER_IDS_FIELD_NUMBER: _ClassVar[int]
    buddy_id: str
    user_ids: _containers.RepeatedScalarFieldContainer[str]
    def __init__(self, buddy_id: _Optional[str] = ..., user_ids: _Optional[_Iterable[str]] = ...) -> None: ...

class CreateMatchesResponse(_message.Message):
    __slots__ = ("parties", "unmatched_user_ids", "unmatched_buddy_ids")
    PARTIES_FIELD_NUMBER: _ClassVar[int]
    UNMATCHED_USER_IDS_FIELD_NUMBER: _ClassVar[int]
    UNMATCHED_BUDDY_IDS_FIELD_NUMBER: _ClassVar[int]
    parties: _containers.RepeatedCompositeFieldContainer[Party]
    unmatched_user_ids: _containers.RepeatedScalarFieldContainer[str]
    unmatched_buddy_ids: _containers.RepeatedScalarFieldContainer[str]
    def __init__(self, parties: _Optional[_Iterable[_Union[Party, _Mapping]]] = ..., unmatched_user_ids: _Optional[_Iterable[str]] = ..., unmatched_buddy_ids: _Optional[_Iterable[str]] = ...) -> None: ...

class Party(_message.Message):
    __slots__ = ("user_ids",)
    USER_IDS_FIELD_NUMBER: _ClassVar[int]
    user_ids: _containers.RepeatedScalarFieldContainer[str]
    def __init__(self, user_ids: _Optional[_Iterable[str]] = ...) -> None: ...

import datetime

from google.protobuf import timestamp_pb2 as _timestamp_pb2
from google.protobuf.internal import containers as _containers
from google.protobuf import descriptor as _descriptor
from google.protobuf import message as _message
from collections.abc import Iterable as _Iterable, Mapping as _Mapping
from typing import ClassVar as _ClassVar, Optional as _Optional, Union as _Union

DESCRIPTOR: _descriptor.FileDescriptor

class GetDestinationRecommendationRequest(_message.Message):
    __slots__ = ("party_id", "start_at", "end_at", "price_level", "max_destination_count", "excluded_destination_names")
    PARTY_ID_FIELD_NUMBER: _ClassVar[int]
    START_AT_FIELD_NUMBER: _ClassVar[int]
    END_AT_FIELD_NUMBER: _ClassVar[int]
    PRICE_LEVEL_FIELD_NUMBER: _ClassVar[int]
    MAX_DESTINATION_COUNT_FIELD_NUMBER: _ClassVar[int]
    EXCLUDED_DESTINATION_NAMES_FIELD_NUMBER: _ClassVar[int]
    party_id: str
    start_at: _timestamp_pb2.Timestamp
    end_at: _timestamp_pb2.Timestamp
    price_level: int
    max_destination_count: int
    excluded_destination_names: _containers.RepeatedScalarFieldContainer[str]
    def __init__(self, party_id: _Optional[str] = ..., start_at: _Optional[_Union[datetime.datetime, _timestamp_pb2.Timestamp, _Mapping]] = ..., end_at: _Optional[_Union[datetime.datetime, _timestamp_pb2.Timestamp, _Mapping]] = ..., price_level: _Optional[int] = ..., max_destination_count: _Optional[int] = ..., excluded_destination_names: _Optional[_Iterable[str]] = ...) -> None: ...

class GetDestinationRecommendationResponse(_message.Message):
    __slots__ = ("destinations", "timestamp")
    DESTINATIONS_FIELD_NUMBER: _ClassVar[int]
    TIMESTAMP_FIELD_NUMBER: _ClassVar[int]
    destinations: _containers.RepeatedCompositeFieldContainer[Destination]
    timestamp: _timestamp_pb2.Timestamp
    def __init__(self, destinations: _Optional[_Iterable[_Union[Destination, _Mapping]]] = ..., timestamp: _Optional[_Union[datetime.datetime, _timestamp_pb2.Timestamp, _Mapping]] = ...) -> None: ...

class Destination(_message.Message):
    __slots__ = ("rank", "name", "latitude", "longitude", "url")
    RANK_FIELD_NUMBER: _ClassVar[int]
    NAME_FIELD_NUMBER: _ClassVar[int]
    LATITUDE_FIELD_NUMBER: _ClassVar[int]
    LONGITUDE_FIELD_NUMBER: _ClassVar[int]
    URL_FIELD_NUMBER: _ClassVar[int]
    rank: int
    name: str
    latitude: float
    longitude: float
    url: str
    def __init__(self, rank: _Optional[int] = ..., name: _Optional[str] = ..., latitude: _Optional[float] = ..., longitude: _Optional[float] = ..., url: _Optional[str] = ...) -> None: ...

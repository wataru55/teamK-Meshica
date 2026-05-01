import argparse
import json
from datetime import UTC
from datetime import datetime

import grpc
from dotenv import load_dotenv
from google.protobuf.json_format import MessageToDict
from google.protobuf.timestamp_pb2 import Timestamp
from internal.destination_recommender.v1 import destination_recommender_pb2
from internal.destination_recommender.v1 import destination_recommender_pb2_grpc

load_dotenv()


def _parse_datetime(value: str) -> datetime:
    """ISO 8601 文字列を UTC の日時へ変換する"""
    parsed = datetime.fromisoformat(value.replace("Z", "+00:00"))
    if parsed.tzinfo is None:
        raise ValueError("datetime must include timezone offset")
    return parsed.astimezone(UTC)


def _parse_excluded_destination_names(excluded_destination_names: str) -> list[str]:
    """カンマ区切りの除外目的地名を一覧へ正規化する"""
    return [
        destination_name.strip()
        for destination_name in excluded_destination_names.split(",")
        if destination_name.strip()
    ]


def parse_args() -> argparse.Namespace:
    """デバッグ用 gRPC クライアントの引数を解釈する"""
    parser = argparse.ArgumentParser(description="Debug client for destination recommender gRPC server.")
    parser.add_argument(
        "--host",
        default="127.0.0.1",
        help="gRPC server host. Defaults to HOST env or 127.0.0.1.",
    )
    parser.add_argument(
        "--port",
        type=int,
        default=50051,
        help="gRPC server port. Defaults to PORT env or 50051.",
    )
    parser.add_argument(
        "--party-id",
        default="debug-party",
        help="party_id to send. Defaults to PARTY_ID env or debug-party.",
    )
    parser.add_argument(
        "--start-at",
        default="2026-04-21T12:00:00+09:00",
        help="Desired visit start time in ISO 8601, e.g. 2026-04-21T12:00:00+09:00.",
    )
    parser.add_argument(
        "--end-at",
        default="2026-04-21T13:30:00+09:00",
        help="Desired visit end time in ISO 8601, e.g. 2026-04-21T13:30:00+09:00.",
    )
    parser.add_argument(
        "--price-level",
        type=int,
        default=2,
        help="Maximum Google Places price level to allow. Use 1-4, or 0 to omit.",
    )
    parser.add_argument(
        "--max-destination-count",
        type=int,
        default=20,
        help="Maximum number of destinations to return. Use 0 to omit.",
    )
    parser.add_argument(
        "--excluded-destination-names",
        default="",
        help="Comma-separated destination names to exclude from recommendations.",
    )
    return parser.parse_args()


def main() -> None:
    """gRPC サーバーへデバッグ用のリクエストを送信する"""
    args = parse_args()
    target = f"{args.host}:{args.port}"
    if bool(args.start_at) != bool(args.end_at):
        raise ValueError("start-at and end-at must be set together")
    if args.price_level < 0 or args.price_level > 4:
        raise ValueError("price-level must be between 1 and 4, or 0 to omit")
    if args.max_destination_count < 0:
        raise ValueError("max-destination-count must be greater than 0, or 0 to omit")
    request = destination_recommender_pb2.GetDestinationRecommendationRequest(
        party_id=args.party_id,
        price_level=args.price_level,
        max_destination_count=args.max_destination_count,
        blacklist=[
            destination_recommender_pb2.PlaceID(value=destination_name)
            for destination_name in _parse_excluded_destination_names(args.excluded_destination_names)
        ],
    )
    if args.start_at and args.end_at:
        start_at = Timestamp()
        start_at.FromDatetime(_parse_datetime(args.start_at))
        end_at = Timestamp()
        end_at.FromDatetime(_parse_datetime(args.end_at))
        request.start_at.CopyFrom(start_at)
        request.end_at.CopyFrom(end_at)

    with grpc.insecure_channel(target) as channel:
        stub = destination_recommender_pb2_grpc.DestinationRecommenderServiceStub(channel)
        response = stub.GetDestinationRecommendation(request)

    print(
        json.dumps(
            MessageToDict(
                response,
                preserving_proto_field_name=True,
            ),
            ensure_ascii=False,
            indent=2,
        )
    )


if __name__ == "__main__":
    main()

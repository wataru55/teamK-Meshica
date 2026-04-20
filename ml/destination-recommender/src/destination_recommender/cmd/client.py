import argparse
import json
import os

import grpc
from dotenv import load_dotenv
from google.protobuf.json_format import MessageToDict

from destination_recommender.infra.proto.internal.destination_recommender.v1 import destination_recommender_pb2
from destination_recommender.infra.proto.internal.destination_recommender.v1 import destination_recommender_pb2_grpc

load_dotenv()

# Environment variables used in this file.
HOST = os.getenv("HOST", "127.0.0.1")
PORT = int(os.getenv("PORT", "50051"))
PARTY_ID = os.getenv("PARTY_ID", "debug-party")


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(description="Debug client for destination recommender gRPC server.")
    parser.add_argument(
        "--host",
        default=HOST,
        help="gRPC server host. Defaults to HOST env or 127.0.0.1.",
    )
    parser.add_argument(
        "--port",
        type=int,
        default=PORT,
        help="gRPC server port. Defaults to PORT env or 50051.",
    )
    parser.add_argument(
        "--party-id",
        default=PARTY_ID,
        help="party_id to send. Defaults to PARTY_ID env or debug-party.",
    )
    return parser.parse_args()


def main() -> None:
    args = parse_args()
    target = f"{args.host}:{args.port}"

    with grpc.insecure_channel(target) as channel:
        stub = destination_recommender_pb2_grpc.DestinationRecommenderServiceStub(channel)
        response = stub.GetDestinationRecommendation(
            destination_recommender_pb2.GetDestinationRecommendationRequest(
                party_id=args.party_id,
            )
        )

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

import argparse
import json

import grpc
from internal.topic_generator.v1 import topic_generator_pb2
from internal.topic_generator.v1 import topic_generator_pb2_grpc


def parse_args() -> argparse.Namespace:
    """CLI 引数を解釈する"""
    parser = argparse.ArgumentParser(description="トピックジェネレーター gRPC クライアント")
    parser.add_argument("--host", default="127.0.0.1")
    parser.add_argument("--port", type=int, default=50053)
    parser.add_argument("--party-id", required=True, help="トピック生成対象の party ID")
    return parser.parse_args()


def main() -> None:
    """トピック生成サーバーへリクエストを送る"""
    args = parse_args()
    with grpc.insecure_channel(f"{args.host}:{args.port}") as channel:
        stub = topic_generator_pb2_grpc.TopicGeneratorServiceStub(channel)
        response = stub.GenerateTopic(topic_generator_pb2.GenerateTopicRequest(party_id=args.party_id))
    print(
        json.dumps(
            {"topics": [{"rank": topic.rank, "name": topic.name} for topic in response.topics]},
            ensure_ascii=False,
        )
    )


if __name__ == "__main__":
    main()

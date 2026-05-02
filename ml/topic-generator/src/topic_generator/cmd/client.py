import argparse
import json

import grpc
from internal.topic_generator.v1 import topic_generator_pb2
from internal.topic_generator.v1 import topic_generator_pb2_grpc

from topic_generator.domain.topic_count import MAX_TOPIC_COUNT
from topic_generator.domain.topic_count import MIN_TOPIC_COUNT


def parse_args() -> argparse.Namespace:
    """CLI 引数を解釈する"""
    parser = argparse.ArgumentParser(description="トピックジェネレーター gRPC クライアント")
    parser.add_argument("--host", default="127.0.0.1")
    parser.add_argument("--port", type=int, default=50053)
    parser.add_argument("--party-id", required=True, help="トピック生成対象の party ID")
    parser.add_argument("--topic-count", type=int, required=True, help="生成するトピック数")
    return parser.parse_args()


def main() -> None:
    """トピック生成サーバーへリクエストを送る"""
    args = parse_args()
    if args.topic_count < MIN_TOPIC_COUNT or args.topic_count > MAX_TOPIC_COUNT:
        raise SystemExit("topic-count must be between 1 and 10")
    with grpc.insecure_channel(f"{args.host}:{args.port}") as channel:
        stub = topic_generator_pb2_grpc.TopicGeneratorServiceStub(channel)
        response = stub.GenerateTopic(
            topic_generator_pb2.GenerateTopicRequest(party_id=args.party_id, topic_count=args.topic_count)
        )
    print(
        json.dumps(
            {"topics": [{"rank": topic.rank, "name": topic.name} for topic in response.topics]},
            ensure_ascii=False,
        )
    )


if __name__ == "__main__":
    main()

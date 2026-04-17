import argparse
import sys
from concurrent import futures

import grpc
from generated.internal.matchmaking.v1.matching_pb2_grpc import add_MatchmakingServiceServicer_to_server

from matching.algorithm import RandomMatchingAlgorithm
from matching.match_maker import MatchmakingService


def serve(port: str, max_workers: int) -> None:
    server = grpc.server(futures.ThreadPoolExecutor(max_workers=max_workers))
    add_MatchmakingServiceServicer_to_server(MatchmakingService(algorithm=RandomMatchingAlgorithm()), server)
    server.add_insecure_port(f"[::]:{port}")
    server.start()
    print(f"gRPC server started on port {port}", flush=True)
    server.wait_for_termination()


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--port", default="50051")
    parser.add_argument("--max-workers", type=int, default=10)
    args = parser.parse_args()
    sys.exit(serve(port=args.port, max_workers=args.max_workers))

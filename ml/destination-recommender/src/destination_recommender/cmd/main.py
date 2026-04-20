import logging
import os

from dotenv import load_dotenv

from destination_recommender.infra.server import build_server

load_dotenv()

# Environment variables used in this file.
LOG_LEVEL = os.getenv("LOG_LEVEL", "INFO")
HOST = os.getenv("HOST", "0.0.0.0")
PORT = int(os.getenv("PORT", "50051"))


def main() -> None:
    logging.basicConfig(
        level=LOG_LEVEL,
        format="%(asctime)s %(levelname)s %(name)s %(message)s",
    )
    server = build_server()
    listen_address = f"{HOST}:{PORT}"
    server.add_insecure_port(listen_address)
    server.start()
    logging.info("destination recommender listening on %s", listen_address)
    server.wait_for_termination()


if __name__ == "__main__":
    main()

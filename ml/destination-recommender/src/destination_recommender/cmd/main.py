import argparse
import os

from dotenv import load_dotenv
from sentry_ml import init_sentry
from sqlalchemy.engine import URL

from destination_recommender.infra.server import build_server
from destination_recommender.utils.logger import get_logger

logger = get_logger(__name__)

load_dotenv()

GOOGLE_MAPS_API_KEY = os.getenv("GOOGLE_MAPS_API_KEY")

_REQUIRED_DATABASE_ENV_KEYS = ("DB_USER", "DB_PASSWORD", "DB_HOST", "DB_PORT", "DB_NAME")


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(description="目的地レコメンドエージェントgRPCサーバー")
    parser.add_argument("--host", default="0.0.0.0", help="gRPCサーバーのホスト")
    parser.add_argument("--port", type=int, default=50051, help="gRPCサーバーのポート")
    parser.add_argument(
        "--user-repository-provider", default="sqlalchemy", help="ユーザーリポジトリのプロバイダ (sqlalchemy)"
    )
    parser.add_argument("--search-nearby-provider", default="google", help="SearchNearbyのプロバイダ (googleのみ)")
    parser.add_argument(
        "--search-candidates-per-food-type",
        type=int,
        default=20,
        help="food type ごとに取得する候補数",
    )
    parser.add_argument("--search-radius-meters", type=float, default=500, help="SearchNearbyの半径 (メートル)")
    parser.add_argument("--llm-provider", default="anthropic", help="LLMのプロバイダ (anthropicのみ)")
    parser.add_argument("--llm-model-name", default="claude-opus-4-7", help="LLMのモデル名")
    parser.add_argument("--llm-max-tokens", type=int, default=8192, help="LLMの最大トークン数")
    parser.add_argument("--llm-timeout-seconds", type=int, default=30, help="LLMのタイムアウト秒数")
    return parser.parse_args()


def build_database_url() -> str | None:
    """分割された DB 設定から SQLAlchemy 用の DATABASE_URL を組み立てる"""
    raw_db_config = {key: os.getenv(key) for key in _REQUIRED_DATABASE_ENV_KEYS}
    if all(value is None for value in raw_db_config.values()):
        return None

    missing_keys = [key for key, value in raw_db_config.items() if not value]
    if missing_keys:
        raise ValueError(f"missing database config: {', '.join(missing_keys)}")

    db_config = {key: value for key, value in raw_db_config.items() if value}
    try:
        db_port = int(db_config["DB_PORT"])
    except ValueError as exc:
        raise ValueError("DB_PORT must be an integer") from exc

    query = {}
    db_sslmode = os.getenv("DB_SSLMODE")
    if db_sslmode:
        query["sslmode"] = db_sslmode

    database_url = URL.create(
        "postgresql+psycopg",
        username=db_config["DB_USER"],
        password=db_config["DB_PASSWORD"],
        host=db_config["DB_HOST"],
        port=db_port,
        database=db_config["DB_NAME"],
        query=query,
    )
    return database_url.render_as_string(hide_password=False)


def main() -> None:
    """目的地推薦の gRPC サーバーを起動する"""

    # Initialize Sentry first so failures during bootstrap (arg parsing,
    # DB URL composition, server build) are captured.
    init_sentry("destination-recommender")
    args = parse_args()
    database_url = build_database_url()

    logger.info(f"starting destination recommender server, host={args.host}, port={args.port}")

    server = build_server(
        user_repository_provider=args.user_repository_provider,
        database_url=database_url,
        search_nearby_provider=args.search_nearby_provider,
        google_maps_api_key=GOOGLE_MAPS_API_KEY,
        search_candidates_per_food_type=args.search_candidates_per_food_type,
        llm_provider=args.llm_provider,
        llm_model=args.llm_model_name,
        llm_max_tokens=args.llm_max_tokens,
        llm_timeout_seconds=args.llm_timeout_seconds,
        search_radius_meters=args.search_radius_meters,
    )
    listen_address = f"{args.host}:{args.port}"
    server.add_insecure_port(listen_address)
    server.start()

    logger.info(f"destination recommender listening on {listen_address}")
    server.wait_for_termination()


if __name__ == "__main__":
    main()

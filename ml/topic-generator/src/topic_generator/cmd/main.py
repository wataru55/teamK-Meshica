import argparse
import os

from dotenv import load_dotenv
from sentry_ml import init_sentry
from sqlalchemy.engine import URL

from topic_generator.infra.server import build_server
from topic_generator.utils.logger import get_logger

logger = get_logger(__name__)

_REQUIRED_DATABASE_ENV_KEYS = ("DB_USER", "DB_PASSWORD", "DB_HOST", "DB_PORT", "DB_NAME")


def parse_args() -> argparse.Namespace:
    """CLI 引数を解釈する"""
    load_dotenv()
    parser = argparse.ArgumentParser(description="トピックジェネレーターgRPCサーバー")
    parser.add_argument("--host", default=os.getenv("HOST", "0.0.0.0"), help="gRPCサーバーのホスト")
    parser.add_argument(
        "--port",
        type=int,
        default=int(os.getenv("GRPC_PORT", "50053")),
        help="gRPCサーバーのポート",
    )
    parser.add_argument(
        "--max-workers",
        type=int,
        default=int(os.getenv("GRPC_MAX_WORKERS", "4")),
    )
    parser.add_argument(
        "--user-repository-provider",
        default=os.getenv("USER_REPOSITORY_PROVIDER", "sqlalchemy"),
        help="ユーザーリポジトリのプロバイダ (sqlalchemy)",
    )
    parser.add_argument("--llm-provider", default=os.getenv("LLM_PROVIDER", "anthropic"))
    parser.add_argument(
        "--llm-model-name",
        default=os.getenv("LLM_MODEL_NAME", "claude-opus-4-7"),
    )
    parser.add_argument(
        "--llm-max-tokens",
        type=int,
        default=int(os.getenv("LLM_MAX_TOKENS", "8192")),
    )
    parser.add_argument(
        "--llm-timeout-seconds",
        type=int,
        default=int(os.getenv("LLM_TIMEOUT_SECONDS", "30")),
    )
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
    """gRPC サーバーを起動する"""
    # Initialize Sentry first so failures during bootstrap (arg parsing,
    # DB URL composition, server build) are captured.
    init_sentry("topic-generator")
    args = parse_args()
    if args.max_workers <= 0:
        raise ValueError("max-workers must be positive")
    database_url = build_database_url()

    logger.info(
        "starting topic generator server host=%s port=%s user_repository_provider=%s",
        args.host,
        args.port,
        args.user_repository_provider,
    )
    server = build_server(
        llm_provider=args.llm_provider,
        llm_model=args.llm_model_name,
        llm_max_tokens=args.llm_max_tokens,
        llm_timeout_seconds=args.llm_timeout_seconds,
        max_workers=args.max_workers,
        user_repository_provider=args.user_repository_provider,
        database_url=database_url,
    )
    listen_address = f"{args.host}:{args.port}"
    server.add_insecure_port(listen_address)
    server.start()

    logger.info("topic generator listening on %s", listen_address)
    server.wait_for_termination()


if __name__ == "__main__":
    main()

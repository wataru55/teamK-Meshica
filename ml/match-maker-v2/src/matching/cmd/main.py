from __future__ import annotations

import argparse
import os
import sys
from urllib.parse import quote_plus

from dotenv import load_dotenv
from sentry_ml import init_sentry

from matching.interface.server import _ALGORITHM_NAME
from matching.interface.server import build_server
from matching.logger import configure_logging
from matching.logger import get_logger

_DEFAULT_HOST = "[::]"
_DEFAULT_PORT = 50051
_DEFAULT_MAX_WORKERS = 10
_DEFAULT_REGION_RADIUS_METERS = 5_000.0
_DEFAULT_ENCOUNTER_ALPHA = 3.0
_DEFAULT_ENCOUNTER_DECAY_DAYS = 90.0
_DEFAULT_ENCOUNTER_WINDOW_DAYS = 365.0
_DEFAULT_LOG_LEVEL = "INFO"
_DEFAULT_DB_POOL_PRE_PING = True
_DEFAULT_DB_POOL_SIZE = 5
_DEFAULT_DB_MAX_OVERFLOW = 10
_LOG_LEVEL_CHOICES = ("DEBUG", "INFO", "WARNING", "ERROR", "CRITICAL")
_DB_DIALECT = "postgresql+psycopg"
_DB_ENV_VARS = ("DB_USER", "DB_PASSWORD", "DB_HOST", "DB_PORT", "DB_NAME")

_logger = get_logger(__name__)


def _build_database_url() -> str:
    """Compose the SQLAlchemy URL from individual DB env vars."""
    config = {var: os.environ.get(var) for var in _DB_ENV_VARS}
    missing = [var for var, value in config.items() if not value]
    if missing:
        raise RuntimeError(
            f"missing database env vars: {', '.join(missing)} (set them via .env or your secret manager)",
        )
    return (
        f"{_DB_DIALECT}://{quote_plus(config['DB_USER'])}:{quote_plus(config['DB_PASSWORD'])}"
        f"@{config['DB_HOST']}:{config['DB_PORT']}/{config['DB_NAME']}"
    )


def serve(
    *,
    host: str,
    port: int,
    max_workers: int,
    region_radius_meters: float,
    encounter_alpha: float,
    encounter_decay_days: float,
    encounter_window_days: float,
    database_url: str,
    db_pool_pre_ping: bool,
    db_pool_size: int,
    db_max_overflow: int,
    log_level: str,
) -> None:
    configure_logging(log_level)
    server = build_server(
        database_url=database_url,
        region_radius_meters=region_radius_meters,
        encounter_alpha=encounter_alpha,
        encounter_decay_days=encounter_decay_days,
        encounter_window_days=encounter_window_days,
        db_pool_pre_ping=db_pool_pre_ping,
        db_pool_size=db_pool_size,
        db_max_overflow=db_max_overflow,
        max_workers=max_workers,
    )
    server.add_insecure_port(f"{host}:{port}")
    server.start()
    _logger.info(
        f"grpc_server_started host={host} port={port} algorithm={_ALGORITHM_NAME} "
        f"region_radius_meters={region_radius_meters:.0f} encounter_alpha={encounter_alpha:.2f} "
        f"decay_days={encounter_decay_days:.0f} window_days={encounter_window_days:.0f} "
        f"max_workers={max_workers}"
    )
    server.wait_for_termination()


def _parse_args(argv: list[str] | None = None) -> argparse.Namespace:
    parser = argparse.ArgumentParser(description="match-maker-v2 gRPC server (proximity-greedy)")
    parser.add_argument("--host", default=_DEFAULT_HOST)
    parser.add_argument("--port", type=int, default=_DEFAULT_PORT)
    parser.add_argument("--max-workers", type=int, default=_DEFAULT_MAX_WORKERS)
    parser.add_argument("--region-radius-meters", type=float, default=_DEFAULT_REGION_RADIUS_METERS)
    parser.add_argument("--encounter-alpha", type=float, default=_DEFAULT_ENCOUNTER_ALPHA)
    parser.add_argument("--encounter-decay-days", type=float, default=_DEFAULT_ENCOUNTER_DECAY_DAYS)
    parser.add_argument("--encounter-window-days", type=float, default=_DEFAULT_ENCOUNTER_WINDOW_DAYS)
    parser.add_argument(
        "--db-pool-pre-ping",
        action=argparse.BooleanOptionalAction,
        default=_DEFAULT_DB_POOL_PRE_PING,
        help="run a SELECT 1 health check before each pool checkout (default: enabled)",
    )
    parser.add_argument("--db-pool-size", type=int, default=_DEFAULT_DB_POOL_SIZE)
    parser.add_argument("--db-max-overflow", type=int, default=_DEFAULT_DB_MAX_OVERFLOW)
    parser.add_argument("--log-level", default=_DEFAULT_LOG_LEVEL, choices=_LOG_LEVEL_CHOICES)
    return parser.parse_args(argv)


def main(argv: list[str] | None = None) -> int:
    # Load .env first so SENTRY_DSN_* is available, then initialize Sentry
    # before the rest of bootstrap (DB URL composition / arg parsing) so
    # those failures are captured.
    load_dotenv()
    init_sentry("match-maker-v2")
    args = _parse_args(argv)
    serve(
        host=args.host,
        port=args.port,
        max_workers=args.max_workers,
        region_radius_meters=args.region_radius_meters,
        encounter_alpha=args.encounter_alpha,
        encounter_decay_days=args.encounter_decay_days,
        encounter_window_days=args.encounter_window_days,
        database_url=_build_database_url(),
        db_pool_pre_ping=args.db_pool_pre_ping,
        db_pool_size=args.db_pool_size,
        db_max_overflow=args.db_max_overflow,
        log_level=args.log_level,
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())

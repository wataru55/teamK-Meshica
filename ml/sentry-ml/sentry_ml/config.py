from __future__ import annotations

import os
from pathlib import Path

import sentry_sdk
from dotenv import load_dotenv

_ENV_PATH = Path(__file__).resolve().parent.parent / ".env"


def init_sentry(service_name: str) -> None:
    load_dotenv(_ENV_PATH, override=False)

    env_key = f"SENTRY_DSN_{service_name.upper().replace('-', '_')}"
    dsn = os.getenv(env_key)
    if not dsn:
        return

    sentry_sdk.init(
        dsn=dsn,
        send_default_pii=_env_bool("SENTRY_SEND_DEFAULT_PII", default=True),
        traces_sample_rate=_env_float("SENTRY_TRACES_SAMPLE_RATE", default=1.0),
        profile_session_sample_rate=_env_float("SENTRY_PROFILE_SESSION_SAMPLE_RATE", default=1.0),
        profile_lifecycle=os.getenv("SENTRY_PROFILE_LIFECYCLE", "trace"),
    )


def _env_bool(key: str, *, default: bool) -> bool:
    raw = os.getenv(key)
    if raw is None:
        return default
    return raw.strip().lower() in {"1", "true", "yes", "on"}


def _env_float(key: str, *, default: float) -> float:
    raw = os.getenv(key)
    if raw is None:
        return default
    return float(raw)

"""Sentry の DSN / Ownership Rule / Slack 通知経路を検証するための smoke test。

このスクリプトは検証専用であり、production のリクエスト経路から呼び出してはならない。
SENTRY_DSN を環境変数で渡し、SENTRY_ENVIRONMENT は通知用の検証環境 (例: staging) を指定する。

Usage:
    SENTRY_DSN=... SENTRY_ENVIRONMENT=staging \
    PYTHONPATH=src uv run python src/scripts/sentry_smoke.py "<message>"
"""

import sys

import sentry_sdk

from sentry_observer import configure_sentry

_DEFAULT_MESSAGE = "matchmaker sentry smoke test"
_FLUSH_TIMEOUT_SECONDS = 5.0


def main(message: str) -> int:
    if not configure_sentry():
        print("SENTRY_DSN is empty; aborting", file=sys.stderr)
        return 1
    try:
        raise RuntimeError(message)
    except RuntimeError:
        sentry_sdk.capture_exception()
    sentry_sdk.flush(timeout=_FLUSH_TIMEOUT_SECONDS)
    print(f"sent: {message}")
    return 0


if __name__ == "__main__":
    msg = sys.argv[1] if len(sys.argv) > 1 else _DEFAULT_MESSAGE
    sys.exit(main(msg))

import logging
import os
from typing import Any

import grpc
import sentry_sdk
from sentry_sdk.integrations.grpc import GRPCIntegration

_DEFAULT_SENTRY_ENVIRONMENT = "development"
_DEFAULT_TRACES_SAMPLE_RATE = 0.0
_DEFAULT_PROFILES_SAMPLE_RATE = 0.0
_SERVICE_NAME = "match-maker"

# client 切断 / timeout は本番で日常的に発生するため Sentry には送らない。
# alert routing と quota 保護の観点で drop が安全。
_NOISY_GRPC_CODES = frozenset(
    {
        grpc.StatusCode.CANCELLED,
        grpc.StatusCode.DEADLINE_EXCEEDED,
    }
)

_logger = logging.getLogger(__name__)


def resolve_sentry_dsn(env: dict[str, str] | None = None) -> str:
    source = env if env is not None else os.environ
    return source.get("SENTRY_DSN", "").strip()


def resolve_sentry_environment(env: dict[str, str] | None = None) -> str:
    source = env if env is not None else os.environ
    value = source.get("SENTRY_ENVIRONMENT", _DEFAULT_SENTRY_ENVIRONMENT).strip()
    return value or _DEFAULT_SENTRY_ENVIRONMENT


def _resolve_sample_rate(
    env: dict[str, str] | None,
    key: str,
    default: float,
) -> float:
    source = env if env is not None else os.environ
    raw = source.get(key)
    if raw is None or raw.strip() == "":
        return default
    try:
        value = float(raw)
    except ValueError:
        return default
    if value < 0.0:
        return 0.0
    if value > 1.0:
        return 1.0
    return value


def resolve_traces_sample_rate(env: dict[str, str] | None = None) -> float:
    return _resolve_sample_rate(env, "SENTRY_TRACES_SAMPLE_RATE", _DEFAULT_TRACES_SAMPLE_RATE)


def resolve_profiles_sample_rate(env: dict[str, str] | None = None) -> float:
    return _resolve_sample_rate(env, "SENTRY_PROFILES_SAMPLE_RATE", _DEFAULT_PROFILES_SAMPLE_RATE)


def _drop_noisy_grpc_errors(
    event: dict[str, Any],
    hint: dict[str, Any] | None,
) -> dict[str, Any] | None:
    """Sentry の ``before_send`` フック。

    gRPC の CANCELLED / DEADLINE_EXCEEDED は client 都合の正常系であり、
    本番では大量に発生するため event を drop する。
    """
    if hint is None:
        return event
    exc_info = hint.get("exc_info")
    if exc_info is None:
        return event
    _, exc, _ = exc_info
    if isinstance(exc, grpc.RpcError) and hasattr(exc, "code"):
        try:
            code = exc.code()
        except Exception:  # noqa: BLE001 - defensive: code() が落ちても event は壊さない
            return event
        if code in _NOISY_GRPC_CODES:
            return None
    return event


def configure_sentry(env: dict[str, str] | None = None) -> bool:
    """SENTRY_DSN があれば Sentry を初期化し True を返す。空/未設定なら無効化して False。

    ローカル開発では DSN を空にしておけば Sentry に何も送信されない。
    本番では環境変数 ``SENTRY_DSN`` を設定することで自動的に有効化される。
    PII は扱わない方針のため ``send_default_pii=False`` を固定する。
    """
    dsn = resolve_sentry_dsn(env)
    if not dsn:
        _logger.info("sentry_disabled reason=missing_dsn")
        return False

    source = env if env is not None else os.environ
    traces_sample_rate = resolve_traces_sample_rate(env)
    profiles_sample_rate = resolve_profiles_sample_rate(env)

    sentry_sdk.init(
        dsn=dsn,
        environment=resolve_sentry_environment(env),
        release=source.get("SENTRY_RELEASE") or None,
        integrations=[GRPCIntegration()],
        traces_sample_rate=traces_sample_rate,
        profiles_sample_rate=profiles_sample_rate,
        send_default_pii=False,
        before_send=_drop_noisy_grpc_errors,
    )
    sentry_sdk.set_tag("service", _SERVICE_NAME)
    _logger.info(
        "sentry_enabled service=%s environment=%s release=%s traces=%s profiles=%s",
        _SERVICE_NAME,
        resolve_sentry_environment(env),
        source.get("SENTRY_RELEASE") or "unset",
        traces_sample_rate,
        profiles_sample_rate,
    )
    return True

from unittest.mock import patch

import grpc
from sentry_sdk.integrations.grpc import GRPCIntegration

from sentry_observer import _drop_noisy_grpc_errors
from sentry_observer import configure_sentry
from sentry_observer import resolve_profiles_sample_rate
from sentry_observer import resolve_sentry_dsn
from sentry_observer import resolve_sentry_environment
from sentry_observer import resolve_traces_sample_rate


class TestResolveSentryDsn:
    def test_default_when_env_missing(self) -> None:
        assert resolve_sentry_dsn({}) == ""

    def test_reads_env(self) -> None:
        assert resolve_sentry_dsn({"SENTRY_DSN": "https://key@o0.ingest.sentry.io/1"}) == (
            "https://key@o0.ingest.sentry.io/1"
        )

    def test_whitespace_is_stripped(self) -> None:
        assert resolve_sentry_dsn({"SENTRY_DSN": "  https://key@o0.ingest.sentry.io/1  "}) == (
            "https://key@o0.ingest.sentry.io/1"
        )


class TestResolveSentryEnvironment:
    def test_default_when_env_missing(self) -> None:
        assert resolve_sentry_environment({}) == "development"

    def test_reads_env(self) -> None:
        assert resolve_sentry_environment({"SENTRY_ENVIRONMENT": "production"}) == "production"

    def test_empty_value_falls_back_to_default(self) -> None:
        assert resolve_sentry_environment({"SENTRY_ENVIRONMENT": "   "}) == "development"


class TestResolveTracesSampleRate:
    def test_default_when_env_missing(self) -> None:
        assert resolve_traces_sample_rate({}) == 0.0

    def test_reads_env(self) -> None:
        assert resolve_traces_sample_rate({"SENTRY_TRACES_SAMPLE_RATE": "0.25"}) == 0.25

    def test_invalid_string_falls_back_to_default(self) -> None:
        assert resolve_traces_sample_rate({"SENTRY_TRACES_SAMPLE_RATE": "abc"}) == 0.0

    def test_clamped_to_upper_bound(self) -> None:
        assert resolve_traces_sample_rate({"SENTRY_TRACES_SAMPLE_RATE": "5"}) == 1.0

    def test_clamped_to_lower_bound(self) -> None:
        assert resolve_traces_sample_rate({"SENTRY_TRACES_SAMPLE_RATE": "-0.5"}) == 0.0


class TestResolveProfilesSampleRate:
    def test_default_when_env_missing(self) -> None:
        assert resolve_profiles_sample_rate({}) == 0.0

    def test_reads_env(self) -> None:
        assert resolve_profiles_sample_rate({"SENTRY_PROFILES_SAMPLE_RATE": "0.5"}) == 0.5


class TestConfigureSentry:
    def test_returns_false_when_dsn_missing(self) -> None:
        with patch("sentry_observer.sentry_sdk.init") as mock_init:
            assert configure_sentry({}) is False
            mock_init.assert_not_called()

    def test_returns_false_when_dsn_empty(self) -> None:
        with patch("sentry_observer.sentry_sdk.init") as mock_init:
            assert configure_sentry({"SENTRY_DSN": "   "}) is False
            mock_init.assert_not_called()

    def test_initializes_when_dsn_present(self) -> None:
        env = {
            "SENTRY_DSN": "https://key@o0.ingest.sentry.io/1",
            "SENTRY_ENVIRONMENT": "staging",
            "SENTRY_RELEASE": "abc1234",
            "SENTRY_TRACES_SAMPLE_RATE": "0.1",
            "SENTRY_PROFILES_SAMPLE_RATE": "0.2",
        }
        with patch("sentry_observer.sentry_sdk.init") as mock_init:
            assert configure_sentry(env) is True
            mock_init.assert_called_once()
            kwargs = mock_init.call_args.kwargs
            assert kwargs["dsn"] == "https://key@o0.ingest.sentry.io/1"
            assert kwargs["environment"] == "staging"
            assert kwargs["release"] == "abc1234"
            assert kwargs["traces_sample_rate"] == 0.1
            assert kwargs["profiles_sample_rate"] == 0.2
            assert kwargs["send_default_pii"] is False

    def test_release_is_none_when_env_missing(self) -> None:
        env = {"SENTRY_DSN": "https://key@o0.ingest.sentry.io/1"}
        with patch("sentry_observer.sentry_sdk.init") as mock_init:
            configure_sentry(env)
            assert mock_init.call_args.kwargs["release"] is None

    def test_sample_rates_default_to_zero(self) -> None:
        env = {"SENTRY_DSN": "https://key@o0.ingest.sentry.io/1"}
        with patch("sentry_observer.sentry_sdk.init") as mock_init:
            configure_sentry(env)
            kwargs = mock_init.call_args.kwargs
            assert kwargs["traces_sample_rate"] == 0.0
            assert kwargs["profiles_sample_rate"] == 0.0

    def test_grpc_integration_is_registered(self) -> None:
        env = {"SENTRY_DSN": "https://key@o0.ingest.sentry.io/1"}
        with patch("sentry_observer.sentry_sdk.init") as mock_init:
            configure_sentry(env)
            integrations = mock_init.call_args.kwargs["integrations"]
            assert any(isinstance(i, GRPCIntegration) for i in integrations)

    def test_before_send_hook_is_registered(self) -> None:
        env = {"SENTRY_DSN": "https://key@o0.ingest.sentry.io/1"}
        with patch("sentry_observer.sentry_sdk.init") as mock_init:
            configure_sentry(env)
            assert mock_init.call_args.kwargs["before_send"] is _drop_noisy_grpc_errors

    def test_service_tag_is_set_after_init(self) -> None:
        env = {"SENTRY_DSN": "https://key@o0.ingest.sentry.io/1"}
        with (
            patch("sentry_observer.sentry_sdk.init"),
            patch("sentry_observer.sentry_sdk.set_tag") as mock_set_tag,
        ):
            configure_sentry(env)
            mock_set_tag.assert_any_call("service", "match-maker")

    def test_does_not_emit_capture_message_on_init(self) -> None:
        # 起動時の capture_message は quota 圧迫と alert noise の元になるため送らない。
        env = {"SENTRY_DSN": "https://key@o0.ingest.sentry.io/1"}
        with (
            patch("sentry_observer.sentry_sdk.init"),
            patch("sentry_observer.sentry_sdk.capture_message") as mock_capture,
        ):
            configure_sentry(env)
            mock_capture.assert_not_called()


class _StubRpcError(grpc.RpcError):
    def __init__(self, code: grpc.StatusCode) -> None:
        super().__init__()
        self._code = code

    def code(self) -> grpc.StatusCode:
        return self._code


class TestDropNoisyGrpcErrors:
    def _hint_with(self, exc: BaseException) -> dict[str, object]:
        return {"exc_info": (type(exc), exc, None)}

    def test_drops_cancelled(self) -> None:
        event: dict[str, object] = {"event_id": "x"}
        result = _drop_noisy_grpc_errors(event, self._hint_with(_StubRpcError(grpc.StatusCode.CANCELLED)))
        assert result is None

    def test_drops_deadline_exceeded(self) -> None:
        event: dict[str, object] = {"event_id": "x"}
        result = _drop_noisy_grpc_errors(event, self._hint_with(_StubRpcError(grpc.StatusCode.DEADLINE_EXCEEDED)))
        assert result is None

    def test_keeps_other_grpc_errors(self) -> None:
        event: dict[str, object] = {"event_id": "x"}
        result = _drop_noisy_grpc_errors(event, self._hint_with(_StubRpcError(grpc.StatusCode.INTERNAL)))
        assert result is event

    def test_keeps_non_grpc_exceptions(self) -> None:
        event: dict[str, object] = {"event_id": "x"}
        result = _drop_noisy_grpc_errors(event, self._hint_with(RuntimeError("boom")))
        assert result is event

    def test_keeps_event_when_hint_is_none(self) -> None:
        event: dict[str, object] = {"event_id": "x"}
        assert _drop_noisy_grpc_errors(event, None) is event

    def test_keeps_event_when_exc_info_missing(self) -> None:
        event: dict[str, object] = {"event_id": "x"}
        assert _drop_noisy_grpc_errors(event, {}) is event

    def test_keeps_event_when_code_raises(self) -> None:
        class BrokenRpcError(grpc.RpcError):
            def code(self) -> grpc.StatusCode:
                raise RuntimeError("code() failed")

        event: dict[str, object] = {"event_id": "x"}
        result = _drop_noisy_grpc_errors(event, self._hint_with(BrokenRpcError()))
        assert result is event

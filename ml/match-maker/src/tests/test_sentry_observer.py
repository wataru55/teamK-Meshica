from unittest.mock import patch

from sentry_sdk.integrations.grpc import GRPCIntegration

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

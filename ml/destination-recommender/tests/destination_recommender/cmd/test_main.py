import pytest
from sqlalchemy.engine import make_url

from destination_recommender.cmd.main import build_database_url

_DATABASE_ENV_KEYS = ("DB_USER", "DB_PASSWORD", "DB_HOST", "DB_PORT", "DB_NAME", "DB_SSLMODE")


def _clear_database_env(monkeypatch: pytest.MonkeyPatch) -> None:
    for key in _DATABASE_ENV_KEYS:
        monkeypatch.delenv(key, raising=False)


class TestBuildDatabaseURL:
    def test_returns_none_when_database_env_is_empty(self, monkeypatch: pytest.MonkeyPatch) -> None:
        """[正常系] DB設定がなければURLを生成しない"""
        _clear_database_env(monkeypatch)

        assert build_database_url() is None

    def test_builds_postgresql_url_from_database_env(self, monkeypatch: pytest.MonkeyPatch) -> None:
        """[正常系] DB設定からPostgreSQL URLを生成できる"""
        _clear_database_env(monkeypatch)
        monkeypatch.setenv("DB_USER", "meshica")
        monkeypatch.setenv("DB_PASSWORD", "meshica_dev_password")
        monkeypatch.setenv("DB_HOST", "postgres")
        monkeypatch.setenv("DB_PORT", "5432")
        monkeypatch.setenv("DB_NAME", "meshica")
        monkeypatch.setenv("DB_SSLMODE", "disable")

        url = make_url(build_database_url())

        assert url.drivername == "postgresql+psycopg"
        assert url.username == "meshica"
        assert url.password == "meshica_dev_password"
        assert url.host == "postgres"
        assert url.port == 5432
        assert url.database == "meshica"
        assert url.query == {"sslmode": "disable"}

    def test_rejects_partial_database_env(self, monkeypatch: pytest.MonkeyPatch) -> None:
        """[異常系] DB設定の一部不足はエラーにする"""
        _clear_database_env(monkeypatch)
        monkeypatch.setenv("DB_USER", "meshica")

        with pytest.raises(ValueError, match="missing database config"):
            build_database_url()

    def test_rejects_invalid_database_port(self, monkeypatch: pytest.MonkeyPatch) -> None:
        """[異常系] DBポートが数値でなければエラーにする"""
        _clear_database_env(monkeypatch)
        monkeypatch.setenv("DB_USER", "meshica")
        monkeypatch.setenv("DB_PASSWORD", "meshica_dev_password")
        monkeypatch.setenv("DB_HOST", "postgres")
        monkeypatch.setenv("DB_PORT", "invalid")
        monkeypatch.setenv("DB_NAME", "meshica")

        with pytest.raises(ValueError, match="DB_PORT must be an integer"):
            build_database_url()

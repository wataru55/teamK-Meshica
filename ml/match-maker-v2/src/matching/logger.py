from __future__ import annotations

import logging

_LOG_FORMAT = "%(asctime)s %(levelname)s %(name)s %(message)s"
_DEFAULT_LOG_LEVEL = "INFO"


def configure_logging(level: str = _DEFAULT_LOG_LEVEL) -> None:
    if logging.getLogger().handlers:
        return
    logging.basicConfig(
        level=level,
        format=_LOG_FORMAT,
    )


def get_logger(name: str) -> logging.Logger:
    return logging.getLogger(name)

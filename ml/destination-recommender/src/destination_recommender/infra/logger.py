import logging
import os

from dotenv import load_dotenv

load_dotenv()

# Environment variables used in this file.
LOG_LEVEL = os.getenv("LOG_LEVEL", "INFO").upper()
LOG_FORMAT = os.getenv("LOG_FORMAT", "%(asctime)s %(levelname)s %(name)s %(message)s")

_IS_CONFIGURED = False


def get_logger(name: str) -> logging.Logger:
    _configure_logging()
    return logging.getLogger(name)


def _configure_logging() -> None:
    global _IS_CONFIGURED
    if _IS_CONFIGURED:
        return

    logging.basicConfig(
        level=getattr(logging, LOG_LEVEL, logging.INFO),
        format=LOG_FORMAT,
    )
    _IS_CONFIGURED = True

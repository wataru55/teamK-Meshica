import json
import logging
import traceback


class JsonFormatter(logging.Formatter):
    """JSON 形式のログフォーマッタ"""

    def format(self, record: logging.LogRecord) -> str:
        """ログを JSON 文字列へ変換する"""
        body = {
            "severity": record.levelname,
            "timestamp": self.formatTime(record, self.datefmt),
            "message": record.getMessage(),
        }
        if record.exc_info:
            body["traceback"] = traceback.format_exc()
        return json.dumps(body, ensure_ascii=False)


def get_logger(name: str) -> logging.Logger:
    """topic-generator 共通の logger を返す"""
    logger = logging.getLogger(name)
    logger.setLevel(logging.INFO)
    if not logger.handlers:
        handler = logging.StreamHandler()
        handler.setFormatter(JsonFormatter())
        logger.addHandler(handler)
    logger.propagate = False
    return logger

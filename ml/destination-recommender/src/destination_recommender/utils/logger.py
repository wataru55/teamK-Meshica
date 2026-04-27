import json
import logging
import traceback


class JsonFormatter(logging.Formatter):
    """JSON形式のログフォーマッタ"""

    def format(self, record: logging.LogRecord) -> str:
        """ログをJSON形式にフォーマットする"""
        body = {
            "severity": record.levelname,
            "timestamp": self.formatTime(record, self.datefmt),
            "message": record.getMessage(),
        }
        # エラーが発生した場合はtracebackを追加
        if record.exc_info:
            body["traceback"] = traceback.format_exc()
        return json.dumps(body, ensure_ascii=False)


def get_logger(name: str) -> logging.Logger:
    """汎用的なLoggerを作成する

    Parameters
    ----------
    name : str
        Loggerの名前。通常は__main__でモジュール名を指定する。


    Returns
    -------
    logging.Logger
        Loggerオブジェクト

    Examples
    --------
    >>> from destination_recommender.utils.logger import get_logger
    >>> logger = get_logger(__name__)
    >>> logger.info("Hello, World!")
    """
    logger = logging.getLogger(name)
    logger.setLevel(logging.INFO)
    handler = logging.StreamHandler()
    handler.setFormatter(JsonFormatter())
    logger.addHandler(handler)
    return logger

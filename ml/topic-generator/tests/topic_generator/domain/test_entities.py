import pytest

from topic_generator.domain.entities import Bio
from topic_generator.domain.entities import Topic


class TestBio:
    def test_accepts_non_empty_text(self) -> None:
        """[正常系] text を受け取ることができる"""
        bio = Bio(text="生成AIに関心があります")

        assert bio.text == "生成AIに関心があります"

    def test_rejects_empty_text(self) -> None:
        """[異常系] text が空の場合を受け取ることができない"""
        with pytest.raises(ValueError, match="Bio text must be non-empty"):
            Bio(text="")


class TestTopic:
    def test_accepts_non_negative_rank_and_name(self) -> None:
        """[正常系] rank と name を受け取ることができる"""
        topic = Topic(rank=1, name="最近試して便利だった生成AI活用はありますか？")

        assert topic.rank == 1
        assert topic.name == "最近試して便利だった生成AI活用はありますか？"

    def test_accepts_zero_rank(self) -> None:
        """[正常系] rank が 0 の場合を受け取ることができる"""
        topic = Topic(rank=0, name="普段はどのようなお仕事をしていますか？")

        assert topic.rank == 0

    def test_rejects_empty_name(self) -> None:
        """[異常系] name が空の場合を受け取ることができない"""
        with pytest.raises(ValueError, match="Topic name must be non-empty"):
            Topic(rank=1, name="")

    def test_rejects_negative_rank(self) -> None:
        """[異常系] rank が負の数の場合を受け取ることができない"""
        with pytest.raises(ValueError, match="Topic rank must be non-negative"):
            Topic(rank=-1, name="話題")

from server import resolve_grouping_algorithm
from server import resolve_max_workers
from server import resolve_port


class TestResolvePort:
    def test_default_when_env_missing(self) -> None:
        assert resolve_port({}) == "50051"

    def test_reads_env(self) -> None:
        assert resolve_port({"GRPC_PORT": "50052"}) == "50052"

    def test_unrelated_env_ignored(self) -> None:
        assert resolve_port({"OTHER_PORT": "9999"}) == "50051"


class TestResolveMaxWorkers:
    def test_default_when_env_missing(self) -> None:
        assert resolve_max_workers({}) == 10

    def test_reads_env(self) -> None:
        assert resolve_max_workers({"GRPC_MAX_WORKERS": "20"}) == 20

    def test_invalid_string_falls_back_to_default(self) -> None:
        assert resolve_max_workers({"GRPC_MAX_WORKERS": "not-a-number"}) == 10

    def test_non_positive_falls_back_to_default(self) -> None:
        assert resolve_max_workers({"GRPC_MAX_WORKERS": "0"}) == 10
        assert resolve_max_workers({"GRPC_MAX_WORKERS": "-5"}) == 10


class TestResolveGroupingAlgorithm:
    def test_default_when_env_missing(self) -> None:
        assert resolve_grouping_algorithm({}) == "random"

    def test_random_explicit(self) -> None:
        assert resolve_grouping_algorithm({"MATCHMAKER_GROUPING": "random"}) == "random"

    def test_greedy(self) -> None:
        assert resolve_grouping_algorithm({"MATCHMAKER_GROUPING": "greedy"}) == "greedy"

    def test_case_insensitive_and_trimmed(self) -> None:
        assert resolve_grouping_algorithm({"MATCHMAKER_GROUPING": "  Greedy  "}) == "greedy"

    def test_unknown_value_falls_back_to_default(self) -> None:
        assert resolve_grouping_algorithm({"MATCHMAKER_GROUPING": "annealing"}) == "random"

.PHONY: help setup proto lint fmt test serve clean

PROTO_DIR   := proto
OUT_DIR     := src/generated
PROTO_FILES := v1/matching.proto

help: ## Show this help
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | \
		awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-12s\033[0m %s\n", $$1, $$2}'

setup: ## Install dependencies via uv
	uv sync --frozen

proto: ## Generate Python stubs from .proto files
	rm -rf $(OUT_DIR)
	mkdir -p $(OUT_DIR)
	uv run python -m grpc_tools.protoc \
		--proto_path=$(PROTO_DIR) \
		--python_out=$(OUT_DIR) \
		--grpc_python_out=$(OUT_DIR) \
		--pyi_out=$(OUT_DIR) \
		$(PROTO_FILES)
	touch $(OUT_DIR)/__init__.py
	touch $(OUT_DIR)/v1/__init__.py
	@echo "Proto stubs generated in $(OUT_DIR)"

lint: ## Run ruff linter
	uv run ruff check src/

fmt: ## Run ruff formatter
	uv run ruff format src/
	uv run ruff check --fix src/

test: ## Run pytest
	uv run pytest

serve: ## Start gRPC server
	PYTHONPATH=src uv run python -m server

clean: ## Remove generated files and caches
	rm -rf $(OUT_DIR) .ruff_cache .pytest_cache .coverage htmlcov
	find . -type d -name __pycache__ -exec rm -rf {} +

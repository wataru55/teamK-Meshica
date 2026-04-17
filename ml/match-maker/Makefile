.PHONY: help setup lint fmt test serve clean

ROOT_DIR    := ../..

help: ## Show this help
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | \
		awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-12s\033[0m %s\n", $$1, $$2}'

setup: ## Install dependencies via uv
	uv sync --frozen

lint: ## Run ruff linter
	uv run ruff check src/

fmt: ## Run ruff formatter
	uv run ruff format src/
	uv run ruff check --fix src/

test: ## Run pytest
	uv run pytest

GRPC_PORT    ?= 50051
MAX_WORKERS  ?= 10

serve: ## Start gRPC server
	uv run python src/server.py \
		--port $(GRPC_PORT) \
		--max-workers $(MAX_WORKERS)

clean: ## Remove generated files and caches
	rm -rf src/generated .ruff_cache .pytest_cache .coverage htmlcov
	find . -type d -name __pycache__ -exec rm -rf {} +

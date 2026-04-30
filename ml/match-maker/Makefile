.PHONY: help setup lint fmt test test-unit test-e2e serve up down logs gen-proto clean eval-ca

ROOT_DIR := ../..
COMPOSE  := docker compose -f $(ROOT_DIR)/docker-compose.yaml

GRPC_PORT         ?= 50051
GRPC_MAX_WORKERS  ?= 10
MATCHMAKER_GROUPING ?= random

help: ## Show this help
	@grep -E '^[a-zA-Z_/-]+:.*?## .*$$' $(MAKEFILE_LIST) | \
		awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-14s\033[0m %s\n", $$1, $$2}'

setup: ## Install dependencies
	uv sync --frozen

lint: ## Run ruff linter
	uv run ruff check src/

fmt: ## Run ruff formatter + autofix
	uv run ruff format src/
	uv run ruff check --fix src/

test: ## Run pytest (unit + e2e)
	uv run pytest

test-unit: ## Run only non-e2e tests
	uv run pytest -m "not e2e"

test-e2e: ## Run only e2e tests (starts real gRPC server on ephemeral port)
	uv run pytest -m "e2e and not slow"

serve: ## Start gRPC server locally
	GRPC_PORT=$(GRPC_PORT) \
	GRPC_MAX_WORKERS=$(GRPC_MAX_WORKERS) \
	MATCHMAKER_GROUPING=$(MATCHMAKER_GROUPING) \
	PYTHONPATH=src/generated$(if $(PYTHONPATH),:$(PYTHONPATH),) \
		uv run python src/server.py

up: ## Start matchmaker via docker compose
	$(COMPOSE) up --build matchmaker

down: ## Stop docker compose services
	$(COMPOSE) down

logs: ## Tail matchmaker logs
	$(COMPOSE) logs -f matchmaker

gen-proto: ## Regenerate gRPC stubs (not wired yet)
	@echo "TODO: match-maker 側の proto 生成手順が確定したら実装する"
	@exit 1

eval-ca: ## 公表周辺分布に沿う合成 + 分布比較 + Random レイテンシ（`reports/eval/`, `data/eval/`）
	uv run python scripts/eval/generate_and_evaluate.py

clean: ## Remove generated files and caches
	rm -rf src/generated .ruff_cache .pytest_cache .coverage htmlcov
	find . -type d -name __pycache__ -exec rm -rf {} +

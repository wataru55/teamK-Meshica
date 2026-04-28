include .env

.PHONY: help install format lint test test-slow test-smoke dev dev-call docker-build docker-run docker-call docker-logs docker-stop

CONTAINER_NAME := destination-recommender
DOCKER_RUN_NAME ?= $(CONTAINER_NAME)-local
LOCAL_IMAGE_NAME ?= $(CONTAINER_NAME):local
PLATFORM ?= linux/arm64
HOST ?= 0.0.0.0
PORT ?= 50051
USER_REPOSITORY_PROVIDER ?= dummy
SEARCH_NEARBY_PROVIDER ?= google
SEARCH_CANDIDATES_PER_FOOD_TYPE ?= 20
SEARCH_RADIUS_METERS ?= 800
LLM_PROVIDER ?= anthropic
LLM_MODEL_NAME ?= claude-opus-4-7
LLM_MAX_TOKENS ?= 8192
LLM_TIMEOUT_SECONDS ?= 30
SHORT_SHA := $(shell git rev-parse --short HEAD)
PARTY_ID ?= debug-party
START_AT ?= 2026-04-22T03:00:00Z
END_AT ?= 2026-04-22T04:00:00Z
PRICE_LEVEL ?= 2
MAX_DESTINATION_COUNT ?= 20  # 最大目的地数 (0 の場合は無制限)
EXCLUDED_DESTINATION_NAMES ?= 極味や 渋谷パルコ店 ハンバーグ ステーキ

IMAGE_NAME := $(AWS_REGION).docker.pkg.dev/$(PROJECT_ID)/$(REPOSITORY_NAME)/$(CONTAINER_NAME):$(SHORT_SHA)

help:
	@echo "Usage: make <target>"
	@echo "Targets:"
	@echo "  help: Show this help message"
	@echo "  install: Install dependencies"
	@echo "  dev: Start gRPC server"
	@echo "  dev-call: Call gRPC server"
	@echo "  docker-build: Build local Docker image"
	@echo "  docker-run: Run Docker container in background"
	@echo "  docker-call: Call Dockerized server from host"
	@echo "  docker-logs: Show Docker container logs"
	@echo "  docker-stop: Stop Docker container"
	@echo "    Example: make dev-call PARTY_ID=123"
	@echo "    Example: make dev-call START_AT=2026-04-21T10:00:00+09:00 END_AT=2026-04-21T12:00:00+09:00"
	@echo "    Example: make dev-call PRICE_LEVEL=2"

install:
	mise install
	uv sync

format:
	uv run ruff format src/

lint:
	uv run ruff check src/ --fix

check:
	uv run ty check src/ --ignore unresolved-import

test:
	uv run pytest tests/ -vv --tb=short --cov=src/ --cov-branch --cov-report=term

test-slow:
	uv run pytest tests/ -v -m "slow" --tb=short

test-smoke:
	uv run pytest tests/ -v -m "smoke" --tb=short

dev:
	uv run python -m destination_recommender.cmd.main \
		--host "$(HOST)" \
		--port $(PORT) \
		--user-repository-provider $(USER_REPOSITORY_PROVIDER) \
		--search-nearby-provider $(SEARCH_NEARBY_PROVIDER) \
		--search-candidates-per-food-type $(SEARCH_CANDIDATES_PER_FOOD_TYPE) \
		--search-radius-meters $(SEARCH_RADIUS_METERS) \
		--llm-provider $(LLM_PROVIDER) \
		--llm-model-name $(LLM_MODEL_NAME) \
		--llm-max-tokens $(LLM_MAX_TOKENS) \
		--llm-timeout-seconds $(LLM_TIMEOUT_SECONDS)

dev-call:
	uv run python -m destination_recommender.cmd.client \
		--port $(PORT) \
		--party-id $(PARTY_ID) \
		--price-level $(PRICE_LEVEL) \
		--max-destination-count $(MAX_DESTINATION_COUNT) \
		$(if $(EXCLUDED_DESTINATION_NAMES),--excluded-destination-names "$(EXCLUDED_DESTINATION_NAMES)",) \
		$(if $(START_AT),--start-at "$(START_AT)",) \
		$(if $(END_AT),--end-at "$(END_AT)",)

docker-build:
	docker buildx build --platform $(PLATFORM) -t $(LOCAL_IMAGE_NAME) .

docker-run:
	docker run --rm \
		--name $(DOCKER_RUN_NAME) \
		-p $(PORT):$(PORT) \
		-e GOOGLE_MAPS_API_KEY=$(GOOGLE_MAPS_API_KEY) \
		-e ANTHROPIC_API_KEY=$(ANTHROPIC_API_KEY) \
		$(LOCAL_IMAGE_NAME) \
		-m destination_recommender.cmd.main \
		--host 0.0.0.0 \
		--port $(PORT) \
		--user-repository-provider $(USER_REPOSITORY_PROVIDER) \
		--search-nearby-provider $(SEARCH_NEARBY_PROVIDER) \
		--search-candidates-per-food-type $(SEARCH_CANDIDATES_PER_FOOD_TYPE) \
		--search-radius-meters $(SEARCH_RADIUS_METERS) \
		--llm-provider $(LLM_PROVIDER) \
		--llm-model-name $(LLM_MODEL_NAME) \
		--llm-max-tokens $(LLM_MAX_TOKENS) \
		--llm-timeout-seconds $(LLM_TIMEOUT_SECONDS)

docker-call:
	uv run python -m destination_recommender.cmd.client \
		--host 127.0.0.1 \
		--port $(PORT) \
		--party-id $(PARTY_ID) \
		--price-level $(PRICE_LEVEL) \
		--max-destination-count $(MAX_DESTINATION_COUNT) \
		$(if $(EXCLUDED_DESTINATION_NAMES),--excluded-destination-names "$(EXCLUDED_DESTINATION_NAMES)",) \
		$(if $(START_AT),--start-at "$(START_AT)",) \
		$(if $(END_AT),--end-at "$(END_AT)",)

docker-logs:
	docker logs -f $(DOCKER_RUN_NAME)

docker-stop:
	docker stop $(DOCKER_RUN_NAME)

push:
	docker push $(IMAGE_NAME)

-include ../../backend/.env.local
-include .env

.PHONY: help install format lint check test test-unit test-e2e test-slow test-smoke dev docker-build docker-run docker-call docker-logs docker-stop push

CONTAINER_NAME := destination-recommender
DOCKER_RUN_NAME ?= $(CONTAINER_NAME)-local
LOCAL_IMAGE_NAME ?= $(CONTAINER_NAME):local
DOCKER_NETWORK ?= $(notdir $(abspath ../..))_meshica-network
DOCKER_NETWORK_OPTION := $(if $(DOCKER_NETWORK),--network $(DOCKER_NETWORK),)
DOCKER_DB_HOST ?= $(if $(filter 127.0.0.1 localhost,$(DB_HOST)),postgres,$(DB_HOST))
PLATFORM ?= linux/arm64
HOST ?= 0.0.0.0
PORT ?= 50051
USER_REPOSITORY_PROVIDER ?= sqlalchemy
SEARCH_NEARBY_PROVIDER ?= google
SEARCH_CANDIDATES_PER_FOOD_TYPE ?= 20
SEARCH_RADIUS_METERS ?= 800
LLM_PROVIDER ?= anthropic
LLM_MODEL_NAME ?= claude-opus-4-7
LLM_MAX_TOKENS ?= 8192
LLM_TIMEOUT_SECONDS ?= 30
SHORT_SHA := $(shell git rev-parse --short HEAD)
PARTY_ID ?= 22222222-2222-2222-2222-222222222221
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
	@echo "  test: Run all tests"
	@echo "  test-unit: Run unit tests"
	@echo "  test-e2e: Run e2e tests"
	@echo "  lint: Run ruff check"
	@echo "  check: Run ty check"
	@echo "  docker-build: Build local Docker image"
	@echo "  docker-run: Run Docker container in background"
	@echo "  docker-call: Call Dockerized server from host"
	@echo "  docker-logs: Show Docker container logs"
	@echo "  docker-stop: Stop Docker container"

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

test-unit:
	uv run pytest tests/ -m "not e2e" -vv --tb=short --cov=src/ --cov-branch --cov-report=term

test-e2e:
	uv run pytest tests/ -m e2e -vv -s --tb=short --cov=src/ --cov-branch --cov-report=term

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

docker-build:
	docker buildx build --platform $(PLATFORM) -t $(LOCAL_IMAGE_NAME) .

docker-run:
	docker run --rm \
		--name $(DOCKER_RUN_NAME) \
		$(DOCKER_NETWORK_OPTION) \
		-p $(PORT):$(PORT) \
		-e GOOGLE_MAPS_API_KEY=$(GOOGLE_MAPS_API_KEY) \
		-e ANTHROPIC_API_KEY=$(ANTHROPIC_API_KEY) \
		-e DB_HOST=$(DOCKER_DB_HOST) \
		-e DB_PORT=$(DB_PORT) \
		-e DB_USER=$(DB_USER) \
		-e DB_PASSWORD=$(DB_PASSWORD) \
		-e DB_NAME=$(DB_NAME) \
		-e DB_SSLMODE=$(DB_SSLMODE) \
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

-include ../../backend/.env.local
-include .env

.PHONY: help install format lint check test test-unit test-e2e dev docker-build docker-run docker-call docker-logs docker-stop push

CONTAINER_NAME := topic-generator
DOCKER_RUN_NAME ?= $(CONTAINER_NAME)-local
LOCAL_IMAGE_NAME ?= $(CONTAINER_NAME):local
DOCKER_NETWORK ?= $(notdir $(abspath ../..))_meshica-network
DOCKER_NETWORK_OPTION := $(if $(DOCKER_NETWORK),--network $(DOCKER_NETWORK),)
DOCKER_DB_HOST ?= $(if $(filter 127.0.0.1 localhost,$(DB_HOST)),postgres,$(DB_HOST))
PLATFORM ?= linux/arm64
HOST ?= 0.0.0.0
PORT ?= 50053
GRPC_MAX_WORKERS ?= 4
USER_REPOSITORY_PROVIDER ?= sqlalchemy
LLM_PROVIDER ?= anthropic
LLM_MODEL_NAME ?= claude-opus-4-7
LLM_MAX_TOKENS ?= 512
LLM_TIMEOUT_SECONDS ?= 30
PARTY_ID ?= 22222222-2222-2222-2222-222222222221
TOPIC_COUNT ?= 3
SHORT_SHA := $(shell git rev-parse --short HEAD)
IMAGE_NAME := $(AWS_REGION).docker.pkg.dev/$(PROJECT_ID)/$(REPOSITORY_NAME)/$(CONTAINER_NAME):$(SHORT_SHA)

help:
	@echo "Usage: make <target>"
	@echo "Targets:"
	@echo "  install: Install dependencies"
	@echo "  dev: Start gRPC server"
	@echo "  test: Run all tests"
	@echo "  test-unit: Run unit tests"
	@echo "  test-e2e: Run e2e tests"
	@echo "  lint: Run ruff check"
	@echo "  check: Run ty check"
	@echo "  docker-build/docker-run/docker-call/docker-logs/docker-stop"

install:
	mise install
	uv sync

format:
	uv run ruff format src/ tests/

lint:
	uv run ruff check src/ tests/ --fix

check:
	uv run ty check src/ --ignore unresolved-import

test:
	uv run pytest tests/ -vv --tb=short --cov=src/ --cov-branch --cov-report=term

test-unit:
	uv run pytest tests/ -m "not e2e" -vv --tb=short --cov=src/ --cov-branch --cov-report=term

test-e2e:
	uv run pytest tests/ -m e2e -vv -s --tb=short --cov=src/ --cov-branch --cov-report=term

dev:
	uv run opentelemetry-instrument python -m topic_generator.cmd.main \
		--host "$(HOST)" \
		--port $(PORT) \
		--max-workers $(GRPC_MAX_WORKERS) \
		--user-repository-provider $(USER_REPOSITORY_PROVIDER) \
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
		-e ANTHROPIC_API_KEY=$(ANTHROPIC_API_KEY) \
		-e DB_HOST=$(DOCKER_DB_HOST) \
		-e DB_PORT=$(DB_PORT) \
		-e DB_USER=$(DB_USER) \
		-e DB_PASSWORD=$(DB_PASSWORD) \
		-e DB_NAME=$(DB_NAME) \
		-e DB_SSLMODE=$(DB_SSLMODE) \
		$(LOCAL_IMAGE_NAME) \
		-m topic_generator.cmd.main \
		--host 0.0.0.0 \
		--port $(PORT) \
		--max-workers $(GRPC_MAX_WORKERS) \
		--user-repository-provider $(USER_REPOSITORY_PROVIDER) \
		--llm-provider $(LLM_PROVIDER) \
		--llm-model-name $(LLM_MODEL_NAME) \
		--llm-max-tokens $(LLM_MAX_TOKENS) \
		--llm-timeout-seconds $(LLM_TIMEOUT_SECONDS)

docker-call:
	uv run python -m topic_generator.cmd.client \
		--host 127.0.0.1 \
		--port $(PORT) \
		--party-id $(PARTY_ID) \
		--topic-count $(TOPIC_COUNT)

docker-logs:
	docker logs -f $(DOCKER_RUN_NAME)

docker-stop:
	docker stop $(DOCKER_RUN_NAME)

push:
	docker push $(IMAGE_NAME)

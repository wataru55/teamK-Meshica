include .env

.PHONY: help setup format lint test test-slow test-smoke dev dev-call

PORT := 50051
CONTAINER_NAME := destination-recommender
SHORT_SHA := $(shell git rev-parse --short HEAD)
PARTY_ID ?= debug-party
DESIRED_START_AT ?=
DESIRED_END_AT ?=
PRICE_LEVEL ?= 0
IMAGE_NAME := $(AWS_REGION)-docker.pkg.dev/$(PROJECT_ID)/$(REPOSITORY_NAME)/$(CONTAINER_NAME):$(SHORT_SHA)

help:
	@echo "Usage: make <target>"
	@echo "Targets:"
	@echo "  help: Show this help message"
	@echo "  setup: Install dependencies"
	@echo "  dev: Start gRPC server"
	@echo "  dev-call: Call gRPC server"
	@echo "    Example: make dev-call PARTY_ID=123"
	@echo "    Example: make dev-call DESIRED_START_AT=2026-04-21T10:00:00+09:00 DESIRED_END_AT=2026-04-21T12:00:00+09:00"
	@echo "    Example: make dev-call PRICE_LEVEL=2"

mise:
	mise install

setup:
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
	uv run python -m destination_recommender.cmd.main

dev-call:
	uv run python -m destination_recommender.cmd.client \
		--party-id "$(PARTY_ID)" \
		--price-level "$(PRICE_LEVEL)" \
		$(if $(DESIRED_START_AT),--desired-start-at "$(DESIRED_START_AT)",) \
		$(if $(DESIRED_END_AT),--desired-end-at "$(DESIRED_END_AT)",)

build:
	docker buildx build --platform linux/amd64 -t $(IMAGE_NAME) .

push:
	docker push $(IMAGE_NAME)

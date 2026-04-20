include .env

.PHONY: help install format lint test test-slow test-smoke dev dev-call

PORT := 50051
CONTAINER_NAME := destination-recommender
SHORT_SHA := $(shell git rev-parse --short HEAD)

IMAGE_NAME := $(AWS_REGION)-docker.pkg.dev/$(PROJECT_ID)/$(REPOSITORY_NAME)/$(CONTAINER_NAME):$(SHORT_SHA)

help:
	@echo "Usage: make <target>"
	@echo "Targets:"
	@echo "  help: Show this help message"
	@echo "  install: Install dependencies"
	@echo "  dev: Start gRPC server"
	@echo "  dev-call: Call gRPC server with dummy party_id"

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
	uv run python -m destination_recommender.cmd.main

dev-call:
	uv run python -m destination_recommender.cmd.client

dev-post:
	curl -X POST -H "Content-Type: application/json" -d '{"party_id": "1234567890"}' http://localhost:$(PORT)/destination-recommender/recommend

build:
	docker buildx build --platform linux/amd64 -t $(IMAGE_NAME) .

push:
	docker push $(IMAGE_NAME)

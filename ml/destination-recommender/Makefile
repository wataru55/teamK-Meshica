.PHONY: help install format lint test test-slow test-smoke

help:
	@echo "Usage: make <target>"
	@echo "Targets:"
	@echo "  help: Show this help message"
	@echo "  install: Install dependencies"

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

.PHONY: help setup lint fmt test test-unit test-e2e test-golden serve up down logs clean \
	db/seed-locations db/clear-locations smoke smoke/explain

ROOT_DIR := ../..
COMPOSE  := docker compose -f $(ROOT_DIR)/docker-compose.yaml

HOST                               ?= [::]
PORT                               ?= 50051
MAX_WORKERS                        ?= 10
REGION_RADIUS_METERS               ?= 15000
ENCOUNTER_ALPHA                    ?= 3.0
ENCOUNTER_DECAY_DAYS               ?= 90
ENCOUNTER_WINDOW_DAYS              ?= 365
DB_POOL_PRE_PING                   ?= true
DB_POOL_SIZE                       ?= 5
DB_MAX_OVERFLOW                    ?= 10
LOG_LEVEL                          ?= INFO

# Smoke test (manual gRPC verification) settings
PROTO_DIR          ?= $(ROOT_DIR)/proto
PROTO_FILE         ?= internal/matchmaking/v1/matching.proto
GRPC_HOST          ?= localhost:$(PORT)
POSTGRES_CONTAINER ?= meshica-postgres
POSTGRES_USER      ?= meshica
POSTGRES_DB        ?= meshica
SMOKE_USER_LIMIT   ?= 4
SMOKE_TOKYO_LON    ?= 139.7003
SMOKE_TOKYO_LAT    ?= 35.6588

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

test: ## Run pytest (unit + e2e + golden)
	uv run pytest

test-unit: ## Run only non-e2e tests
	uv run pytest -m "not e2e"

test-e2e: ## Run only e2e tests (starts real gRPC server on ephemeral port)
	uv run pytest -m "e2e and not slow"

test-golden: ## Run only golden snapshot tests
	uv run pytest -m "golden"

serve: ## Start gRPC server locally (requires DB_* env via .env)
	PYTHONPATH=src:src/generated$(if $(PYTHONPATH),:$(PYTHONPATH),) \
		uv run python -m matching.cmd.main \
		--host "$(HOST)" \
		--port $(PORT) \
		--max-workers $(MAX_WORKERS) \
		--region-radius-meters $(REGION_RADIUS_METERS) \
		--encounter-alpha $(ENCOUNTER_ALPHA) \
		--encounter-decay-days $(ENCOUNTER_DECAY_DAYS) \
		--encounter-window-days $(ENCOUNTER_WINDOW_DAYS) \
		$(if $(filter true,$(DB_POOL_PRE_PING)),--db-pool-pre-ping,--no-db-pool-pre-ping) \
		--db-pool-size $(DB_POOL_SIZE) \
		--db-max-overflow $(DB_MAX_OVERFLOW) \
		--log-level $(LOG_LEVEL)

up: ## Start matchmaker via docker compose
	$(COMPOSE) up --build matchmaker-v2

down: ## Stop docker compose services
	$(COMPOSE) down

logs: ## Tail matchmaker logs
	$(COMPOSE) logs -f matchmaker-v2

clean: ## Remove generated files and caches
	rm -rf src/generated .ruff_cache .pytest_cache .coverage htmlcov
	find . -type d -name __pycache__ -exec rm -rf {} +

# ----------------------------------------------------------------------------
# Smoke test: manually verify the running gRPC server end-to-end against PG.
# Requires: backend seed already loaded (`cd backend && make seed/up`),
#           docker-compose `postgres` running, and `make serve` in another shell.
# ----------------------------------------------------------------------------

db/seed-locations: ## Seed users.location near Tokyo Station for smoke testing
	@docker exec $(POSTGRES_CONTAINER) psql -U $(POSTGRES_USER) -d $(POSTGRES_DB) -c "\
	  UPDATE users \
	  SET location = ST_GeogFromText( \
	        'SRID=4326;POINT(' || ($(SMOKE_TOKYO_LON) + random() * 0.005)::text \
	        || ' ' || ($(SMOKE_TOKYO_LAT) + random() * 0.003)::text || ')' \
	      ), \
	      match_making_status = 'waiting' \
	  WHERE location IS NULL;"
	@echo "[ok] users.location populated around Tokyo Station"

db/clear-locations: ## Reset users.location to NULL and status to 'none'
	@docker exec $(POSTGRES_CONTAINER) psql -U $(POSTGRES_USER) -d $(POSTGRES_DB) -c "\
	  UPDATE users SET location = NULL, match_making_status = 'none';"
	@echo "[ok] users.location cleared"

smoke: ## Send a CreateMatches gRPC request using N seeded user_ids
	@command -v grpcurl >/dev/null 2>&1 || { echo "grpcurl not found. Install: brew install grpcurl"; exit 1; }
	@USER_IDS=$$(docker exec $(POSTGRES_CONTAINER) psql -U $(POSTGRES_USER) -d $(POSTGRES_DB) -t -A -c "\
	  SELECT id FROM users \
	  WHERE location IS NOT NULL AND match_making_status = 'waiting' \
	  ORDER BY id LIMIT $(SMOKE_USER_LIMIT);"); \
	if [ -z "$$USER_IDS" ]; then \
	  echo "[error] no waiting users with location. Run: make db/seed-locations"; exit 1; \
	fi; \
	JSON_IDS=$$(echo "$$USER_IDS" | awk 'NF{printf "\"%s\",", $$0}' | sed 's/,$$//'); \
	echo "[info] sending user_ids: $$USER_IDS" | tr '\n' ' '; echo; \
	grpcurl -plaintext \
	  -import-path $(PROTO_DIR) \
	  -proto $(PROTO_FILE) \
	  -d "{ \"user_ids\": [$$JSON_IDS] }" \
	  $(GRPC_HOST) \
	  internal.matchmaking.v1.MatchmakingService/CreateMatches

smoke/explain: ## EXPLAIN ANALYZE the ST_DWithin query (verify GIST index usage)
	@docker exec $(POSTGRES_CONTAINER) psql -U $(POSTGRES_USER) -d $(POSTGRES_DB) -c "\
	  EXPLAIN ANALYZE \
	  SELECT id FROM users \
	  WHERE location IS NOT NULL \
	    AND ST_DWithin( \
	      location, \
	      ST_GeogFromText('SRID=4326;POINT($(SMOKE_TOKYO_LON) $(SMOKE_TOKYO_LAT))'), \
	      $(REGION_RADIUS_METERS) \
	    );"

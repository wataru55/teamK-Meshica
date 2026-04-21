SHELL=/bin/bash

# デフォルト値の設定
ENV ?= local
ENV_FILE ?= .env.$(ENV)

BIN_DIR := $(shell pwd)/bin
SQL_MIGRATE := $(abspath $(BIN_DIR)/sql-migrate)
MIGRATE_OPT ?= -config ./migrations/config/dbconfig.yaml
SEED_OPT ?= -config ./seeder/config/dbconfig.yaml

$(BIN_DIR):
	mkdir -p ./bin

define load-env
	set -a; if [ -f "$(ENV_FILE)" ]; then source "$(ENV_FILE)"; fi; set +a
endef

# tools のビルドルール
.PHONY: sql-migrate
sql-migrate: $(BIN_DIR) $(SQL_MIGRATE)
$(SQL_MIGRATE):
	cd ./tools/sql-migrate && go build -o ../../bin/sql-migrate github.com/rubenv/sql-migrate/sql-migrate

## migration
.PHONY: migrate/up
migrate/up: $(SQL_MIGRATE)
	$(call load-env) && $(SQL_MIGRATE) up -env $(ENV) $(MIGRATE_OPT)

.PHONY: migrate/down
migrate/down: $(SQL_MIGRATE)
	$(call load-env) && $(SQL_MIGRATE) down -env $(ENV) $(MIGRATE_OPT)

.PHONY: migrate/new
migrate/new: $(SQL_MIGRATE)
	@if [ -z "$(NAME)" ]; then echo "NAME is required"; exit 1; fi
	$(SQL_MIGRATE) new -env $(ENV) $(MIGRATE_OPT) $(NAME)

.PHONY: migrate/status
migrate/status: $(SQL_MIGRATE)
	$(call load-env) && $(SQL_MIGRATE) status -env $(ENV) $(MIGRATE_OPT)

## seeder
.PHONY: seed/up
seed/up: $(SQL_MIGRATE)
	$(call load-env) && $(SQL_MIGRATE) up -env $(ENV) $(SEED_OPT)

.PHONY: seed/down
seed/down: $(SQL_MIGRATE)
	$(call load-env) && $(SQL_MIGRATE) down -env $(ENV) $(SEED_OPT)

.PHONY: seed/status
seed/status: $(SQL_MIGRATE)
	$(call load-env) && $(SQL_MIGRATE) status -env $(ENV) $(SEED_OPT)

## help
.PHONY: help
help:
	@echo "Available targets:"
	@echo "  make migrate/up   - Run migrations up"
	@echo "  make migrate/down - Run migrations down"
	@echo "  make migrate/new NAME=xxx - Create a new migration file"
	@echo "  make migrate/status - Show migration status"
	@echo "  make seed/up      - Run seeders up"
	@echo "  make seed/down    - Run seeders down"
	@echo "  make seed/status  - Show seeder status"

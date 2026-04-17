FLUTTER := mise exec -- flutter
ENV ?= dev
DART_DEFINE_DIR := dart_defines
DART_DEFINE_FILE := $(DART_DEFINE_DIR)/$(ENV).json
DART_DEFINE_ARG := --dart-define-from-file=$(DART_DEFINE_FILE)

# 基本コマンド
.PHONY: help
help:
	@printf '%s\n' \
		'Usage: make <target> ENV=<dev|staging|production>' \
		'' \
		'Targets:' \
		'  setup            Trust mise and reset Flutter dependencies' \
		'  clean            Reinstall toolchain and Flutter dependencies' \
		'  run              Run the app with dart-define file' \
		'  format-check     Check Dart formatting'

.PHONY: setup
setup:
	mise trust
	$(MAKE) clean

.PHONY: clean
clean:
	mise install
	$(FLUTTER) clean
	$(FLUTTER) pub get

.PHONY: guard-dart-define
guard-dart-define:
	@test -f "$(DART_DEFINE_FILE)" || (printf 'Missing dart define file: %s\nSet ENV=dev|staging|production.\n' "$(DART_DEFINE_FILE)" && exit 1)

.PHONY: run
run: guard-dart-define
	$(FLUTTER) run $(DART_DEFINE_ARG)


.PHONY: format-check
format-check:
	mise exec -- dart format -o none --set-exit-if-changed $(shell find lib test -name '*.dart' -not -path 'lib/data/service/connect/generated/*')

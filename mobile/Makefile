FLUTTER := mise exec -- flutter
ENV ?= dev
DART_DEFINE_DIR := dart_defines
DART_DEFINE_FILE := $(DART_DEFINE_DIR)/$(ENV).json
DART_DEFINE_ARG := --dart-define-from-file=$(DART_DEFINE_FILE)

# 基本コマンド
.PHONY: help
help:
	@printf '%s\n' \
		'Usage: make <target> ENV=<dev|staging|production|mock>' \
		'' \
		'Targets:' \
		'  setup            Trust mise and reset Flutter dependencies' \
		'  clean            Reinstall toolchain and Flutter dependencies' \
		'  run              Run the app with dart-define file' \
		'  analyze          Run flutter analyze' \
		'  test             Run flutter test with dart-define file' \
		'  verify           Run format, analyze, and test' \
		'  format-check     Check Dart formatting' \
		'  build-runner     Run build_runner code generation'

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
	@test -f "$(DART_DEFINE_FILE)" || (printf 'Missing dart define file: %s\nSet ENV=dev|staging|production|mock.\n' "$(DART_DEFINE_FILE)" && exit 1)

.PHONY: run
run: guard-dart-define
	$(FLUTTER) run $(DART_DEFINE_ARG)

.PHONY: run-matchmaking-error
run-matchmaking-error: guard-dart-define
	$(FLUTTER) run $(DART_DEFINE_ARG) --dart-define=FORCE_MATCHMAKING_ERROR_UI=true


.PHONY: analyze
analyze:
	$(FLUTTER) analyze


.PHONY: test
test: guard-dart-define
	$(FLUTTER) test $(DART_DEFINE_ARG)


.PHONY: verify
verify: format-check analyze test


.PHONY: format-check
format-check:
	mise exec -- dart format -o none --set-exit-if-changed $(shell find lib test -name '*.dart' -not -path 'lib/data/service/connect/generated/*' -not -path 'lib/i18n/*' -not -name '*.freezed.dart' -not -name '*.g.dart' -not -name '*.mocks.dart')

# l10n 生成
.PHONY: l10n
l10n:
	mise exec -- dart run slang

# 自動生成
.PHONY: build-runner
build-runner: l10n
	mise exec -- flutter pub run build_runner build --delete-conflicting-outputs

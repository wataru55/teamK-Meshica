.PHONY: gen gen-mobile gen-backend-public gen-backend-internal gen-ml-internal public internal
gen:
	@if [ -z "$(filter public internal,$(MAKECMDGOALS))" ]; then \
		$(MAKE) gen-mobile && \
		$(MAKE) gen-backend-public && \
		$(MAKE) gen-backend-internal && \
		$(MAKE) gen-ml-internal; \
	elif [ "$(filter public,$(MAKECMDGOALS))" = "public" ]; then \
		$(MAKE) gen-mobile && $(MAKE) gen-backend-public; \
	elif [ "$(filter internal,$(MAKECMDGOALS))" = "internal" ]; then \
		$(MAKE) gen-backend-internal && $(MAKE) gen-ml-internal; \
	fi

gen-mobile:
	cd mobile && make setup
	cd proto && buf generate --template ../buf.gen.mobile.yaml --path public

gen-backend-public:
	cd proto && buf generate --template ../buf.gen.backend.public.yaml --path public

gen-backend-internal:
	cd proto && buf generate --template ../buf.gen.backend.internal.yaml --path internal

gen-ml-internal:
	cd ml/match-maker && make setup
	cd ml/match-maker && rm -rf src/generated
	cd ml/match-maker && mkdir -p src/generated
	cd ml/match-maker && .venv/bin/python -m grpc_tools.protoc \
		--proto_path=../../proto \
		--python_out=src/generated \
		--grpc_python_out=src/generated \
		--pyi_out=src/generated \
		../../proto/internal/matchmaking/v1/matching.proto

public:
	@:

internal:
	@:

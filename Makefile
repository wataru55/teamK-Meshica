BACKEND_GEN_DIR := backend/gen
BACKEND_PUBLIC_GEN_DIR := $(BACKEND_GEN_DIR)/public
BACKEND_INTERNAL_GEN_DIR := backend/src/infrastructure/internal/gen
MOBILE_PUBLIC_GEN_DIR := mobile/lib/data/service/connect/generated/public
ADMIN_WEB_PUBLIC_GEN_DIR := admin-web/src/gen
ML_INTERNAL_GEN_DIR := ml/match-maker/src/generated

.PHONY: gen gen-mobile gen-backend-public gen-backend-internal gen-ml-internal gen-admin-web clean clean-public clean-internal clean-mobile clean-backend-public clean-backend-internal clean-ml-internal clean-admin-web public internal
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

gen-mobile: clean-mobile
	cd mobile && make setup
	cd proto && buf generate --template ../buf.gen.mobile.yaml --path public

gen-backend-public: clean-backend-public
	cd proto && buf generate --template ../buf.gen.backend.public.yaml --path public

gen-backend-internal: clean-backend-internal
	cd proto && buf generate --template ../buf.gen.backend.internal.yaml --path internal

gen-ml-internal: clean-ml-internal
	cd ml/match-maker && make setup
	cd ml/match-maker && mkdir -p src/generated
	cd ml/match-maker && .venv/bin/python -m grpc_tools.protoc \
		--proto_path=../../proto \
		--python_out=src/generated \
		--grpc_python_out=src/generated \
		--pyi_out=src/generated \
		../../proto/internal/matchmaking/v1/matching.proto
	cd ./ml/destination-recommender && \
		make setup && \
		mkdir -p ./src/internal && \
		.venv/bin/python -m grpc_tools.protoc \
		--proto_path=../../proto \
		--python_out=src/destination_recommender/infra/proto \
		--grpc_python_out=src/destination_recommender/infra/proto \
		--pyi_out=src/destination_recommender/infra/proto \
		../../proto/internal/destination_recommender/v1/destination_recommender.proto
	touch ml/match-maker/src/generated/__init__.py
	touch ml/match-maker/src/generated/internal/__init__.py
	touch ml/match-maker/src/generated/internal/matchmaking/__init__.py
	touch ml/match-maker/src/generated/internal/matchmaking/v1/__init__.py
	touch ml/destination-recommender/src/destination_recommender/infra/proto/internal/__init__.py
	touch ml/destination-recommender/src/destination_recommender/infra/proto/internal/destination_recommender/__init__.py
	touch ml/destination-recommender/src/destination_recommender/infra/proto/internal/destination_recommender/v1/__init__.py

gen-admin-web: clean-admin-web
	cd proto && buf generate --template ../buf.gen.admin-web.public.yaml --path public/admin

clean:
	rm -rf $(BACKEND_GEN_DIR)
	rm -rf $(MOBILE_PUBLIC_GEN_DIR)
	rm -rf $(ML_INTERNAL_GEN_DIR)

clean-public: clean-mobile clean-backend-public

clean-internal: clean-backend-internal clean-ml-internal

clean-mobile:
	rm -rf $(MOBILE_PUBLIC_GEN_DIR)

clean-admin-web:
	rm -rf $(ADMIN_WEB_PUBLIC_GEN_DIR)

clean-backend-public:
	rm -rf $(BACKEND_PUBLIC_GEN_DIR)

clean-backend-internal:
	rm -rf $(BACKEND_INTERNAL_GEN_DIR)

clean-ml-internal:
	rm -rf $(ML_INTERNAL_GEN_DIR)
	rm -rf ml/destination-recommender/src/internal/destination_recommender
	rm -rf ml/destination-recommender/src/destination_recommender/infra/proto/internal/destination_recommender

public:
	@:

internal:
	@:

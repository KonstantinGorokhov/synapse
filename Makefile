include .env
export
export PROJECT_ROOT := $(CURDIR)

.PHONY: env-up env-down env-pg-cleanup env-qdrant-cleanup \
        migrate-create migrate-up migrate-down migrate-action

env-up:
	@docker compose up -d

env-down:
	@docker compose down

env-pg-cleanup:
	@printf "Очистить volume postgresql? [y/N] -> "; read ans; \
	if [ "$$ans" = "y" ] || [ "$$ans" = "Y" ]; then \
	  docker compose rm -sf synapse-postgres && \
	  rm -rf out/postgres_data && \
	  echo "postgres volume удалён" && \
	  docker compose up -d synapse-postgres; \
	else \
	  echo "отмена действия"; \
	fi;

env-qdrant-cleanup:
	@printf "Очистить volume qdrant? [y/N] -> "; read ans; \
	if [ "$$ans" = "y" ] || [ "$$ans" = "Y" ]; then \
	  docker compose rm -sf synapse-qdrant && \
	  rm -rf out/qdrant_storage && \
	  rm -rf out/qdrant_snapshots && \
	  echo "qdrant volume удалён" && \
	  docker compose up -d synapse-qdrant; \
	else \
	  echo "отмена действия"; \
	fi;

migrate-create:
	@if [ -z "$$seq" ]; then \
	  echo "отсутствует необходимый параметр seq (make migrate-create seq=init)"; \
	  exit 1; \
	fi;
	@docker compose run --rm synapse-postgres-migrate \
		create \
		-ext sql \
		-dir /migrations \
		-seq "$$seq"

migrate-up:
	@make migrate-action action=up

migrate-down:
	@make migrate-action action=down

migrate-action:
	@if [ -z "$$action" ]; then \
	  echo 'отсутствует необходимый параметр action (make migrate-action action="down 1")'; \
	  exit 1; \
	fi;
	@set -f; docker compose run --rm synapse-postgres-migrate \
		-path /migrations \
		-database "postgres://$${POSTGRES_USER}:$${POSTGRES_PASSWORD}@synapse-postgres:5432/$${POSTGRES_DB}?sslmode=disable" \
		$$action

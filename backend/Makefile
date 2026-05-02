.PHONY: help build run-api run-worker test migrate-up migrate-down migrate-create docker-build docker-up docker-down

help: ## Show this help message
	@echo 'Usage: make [target]'
	@echo ''
	@echo 'Available targets:'
	@awk 'BEGIN {FS = ":.*?## "} /^[a-zA-Z_-]+:.*?## / {printf "  %-20s %s\n", $$1, $$2}' $(MAKEFILE_LIST)

build: ## Build API and worker binaries
	@echo "Building API server..."
	@go build -o bin/api ./cmd/api
	@echo "Building worker..."
	@go build -o bin/worker ./cmd/worker
	@echo "Build complete!"

run-api: ## Run API server
	@go run ./cmd/api/main.go

run-worker: ## Run background worker
	@go run ./cmd/worker/main.go

test: ## Run tests
	@go test -v -cover ./...

test-integration: ## Run integration tests
	@go test -v ./tests/integration/...

migrate-up: ## Run database migrations up
	@migrate -path migrations -database "postgresql://postgres:secret@localhost:5432/siagaid?sslmode=disable" up

migrate-down: ## Run database migrations down
	@migrate -path migrations -database "postgresql://postgres:secret@localhost:5432/siagaid?sslmode=disable" down

migrate-create: ## Create a new migration (usage: make migrate-create name=migration_name)
	@migrate create -ext sql -dir migrations -seq $(name)

docker-build: ## Build Docker images
	@docker-compose build

docker-up: ## Start Docker containers
	@docker-compose up -d

docker-down: ## Stop Docker containers
	@docker-compose down

docker-logs: ## View Docker logs
	@docker-compose logs -f

clean: ## Clean build artifacts
	@rm -rf bin/
	@echo "Clean complete!"

deps: ## Download dependencies
	@go mod download
	@go mod tidy

lint: ## Run linter
	@golangci-lint run

.DEFAULT_GOAL := help

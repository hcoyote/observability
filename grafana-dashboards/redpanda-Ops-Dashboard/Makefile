.PHONY: help install build preview apply diff watch clean clean-output clean-vendor clean-all

# Default target
.DEFAULT_GOAL := help

# Output directory
OUTPUT_DIR := output
DASHBOARD_OUTPUT := $(OUTPUT_DIR)/redpanda-ops-dashboard.json

# Color output
GREEN  := \033[0;32m
YELLOW := \033[0;33m
BLUE   := \033[0;34m
NC     := \033[0m # No Color

help: ## Show this help message
	@echo "$(BLUE)Redpanda Ops Dashboard - Grafonnet Build System$(NC)"
	@echo ""
	@echo "$(GREEN)Available targets:$(NC)"
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "  $(YELLOW)%-20s$(NC) %s\n", $$1, $$2}'
	@echo ""
	@echo "$(GREEN)Environment Variables (for Grafana deployment):$(NC)"
	@echo "  GRAFANA_URL    - Grafana instance URL (required for apply/diff/watch)"
	@echo "  GRAFANA_TOKEN  - Grafana API token (required for apply/diff/watch)"
	@echo ""
	@echo "$(GREEN)Environment Variables (for test environment):$(NC)"
	@echo "  REDPANDA_CLOUD_PROM_URL  - Redpanda Cloud metrics endpoint"
	@echo "  REDPANDA_CLOUD_PROM_USER - Prometheus scrape username"
	@echo "  REDPANDA_CLOUD_PROM_PASS - Prometheus scrape password"

install: ## Install jsonnet dependencies
	@echo "$(GREEN)Installing jsonnet dependencies...$(NC)"
	jb install
	@echo "$(GREEN)Dependencies installed successfully$(NC)"

build: install ## Build dashboard JSON from jsonnet
	@echo "$(GREEN)Building dashboard...$(NC)"
	@mkdir -p $(OUTPUT_DIR)
	jsonnet -J vendor dashboard.jsonnet > $(DASHBOARD_OUTPUT)
	@echo "$(GREEN)Dashboard built: $(DASHBOARD_OUTPUT)$(NC)"
	@echo "$(BLUE)Validating JSON...$(NC)"
	@jq empty $(DASHBOARD_OUTPUT) && echo "$(GREEN)✓ JSON is valid$(NC)" || echo "$(RED)✗ JSON is invalid$(NC)"

preview: build ## Preview generated dashboard JSON
	@echo "$(GREEN)Dashboard Preview:$(NC)"
	@jq . $(DASHBOARD_OUTPUT) | head -50
	@echo ""
	@echo "$(BLUE)Full output available at: $(DASHBOARD_OUTPUT)$(NC)"

stats: build ## Show dashboard statistics
	@echo "$(GREEN)Dashboard Statistics:$(NC)"
	@echo "  Title:   $$(jq -r '.title' $(DASHBOARD_OUTPUT))"
	@echo "  UID:     $$(jq -r '.uid' $(DASHBOARD_OUTPUT))"
	@echo "  Panels:  $$(jq '[.panels[]] | length' $(DASHBOARD_OUTPUT))"
	@echo "  Variables: $$(jq '.templating.list | length' $(DASHBOARD_OUTPUT))"
	@echo ""
	@echo "$(BLUE)Panel Types:$(NC)"
	@jq -r '[.panels[]] | group_by(.type) | map("\(length)x \(.[0].type)") | .[]' $(DASHBOARD_OUTPUT)

diff: ## Show differences between local and Grafana (requires GRAFANA_URL and GRAFANA_TOKEN)
	@echo "$(GREEN)Checking differences with Grafana...$(NC)"
	@if [ -z "$(GRAFANA_URL)" ] || [ -z "$(GRAFANA_TOKEN)" ]; then \
		echo "$(RED)Error: GRAFANA_URL and GRAFANA_TOKEN must be set$(NC)"; \
		exit 1; \
	fi
	grr diff grr.jsonnet

apply: install ## Apply dashboard to Grafana (requires GRAFANA_URL and GRAFANA_TOKEN)
	@echo "$(GREEN)Applying dashboard to Grafana...$(NC)"
	@if [ -z "$(GRAFANA_URL)" ] || [ -z "$(GRAFANA_TOKEN)" ]; then \
		echo "$(RED)Error: GRAFANA_URL and GRAFANA_TOKEN must be set$(NC)"; \
		exit 1; \
	fi
	grr apply grr.jsonnet
	@echo "$(GREEN)Dashboard applied successfully$(NC)"

watch: install ## Watch for changes and auto-apply (requires GRAFANA_URL and GRAFANA_TOKEN)
	@echo "$(GREEN)Watching for changes...$(NC)"
	@if [ -z "$(GRAFANA_URL)" ] || [ -z "$(GRAFANA_TOKEN)" ]; then \
		echo "$(RED)Error: GRAFANA_URL and GRAFANA_TOKEN must be set$(NC)"; \
		exit 1; \
	fi
	grr watch grr.jsonnet

pull: ## Pull dashboard from Grafana (requires GRAFANA_URL and GRAFANA_TOKEN)
	@echo "$(GREEN)Pulling dashboard from Grafana...$(NC)"
	@if [ -z "$(GRAFANA_URL)" ] || [ -z "$(GRAFANA_TOKEN)" ]; then \
		echo "$(RED)Error: GRAFANA_URL and GRAFANA_TOKEN must be set$(NC)"; \
		exit 1; \
	fi
	grr pull Dashboard.redpanda-ops

validate: build ## Validate jsonnet syntax and JSON output
	@echo "$(GREEN)Validating jsonnet files...$(NC)"
	@jsonnet -J vendor dashboard.jsonnet > /dev/null && echo "$(GREEN)✓ dashboard.jsonnet is valid$(NC)"
	@jsonnet helpers.libsonnet > /dev/null && echo "$(GREEN)✓ helpers.libsonnet is valid$(NC)"
	@echo "$(GREEN)Validating JSON output...$(NC)"
	@jq empty $(DASHBOARD_OUTPUT) && echo "$(GREEN)✓ Output JSON is valid$(NC)"
	@echo "$(GREEN)All validations passed$(NC)"

clean-output: ## Clean generated output files only
	@echo "$(YELLOW)Cleaning output files...$(NC)"
	rm -rf $(OUTPUT_DIR)
	@echo "$(GREEN)Output files cleaned$(NC)"

clean-vendor: ## Clean vendor dependencies only
	@echo "$(YELLOW)Cleaning vendor dependencies...$(NC)"
	rm -rf vendor/ jsonnetfile.lock.json
	@echo "$(GREEN)Vendor dependencies cleaned$(NC)"

clean: clean-output ## Clean output files and build artifacts
	@echo "$(GREEN)Cleaned successfully$(NC)"

clean-all: clean-output clean-vendor ## Clean everything (output, vendor, lock files)
	@echo "$(GREEN)Everything cleaned$(NC)"

fmt: ## Format jsonnet files (requires jsonnetfmt)
	@echo "$(GREEN)Formatting jsonnet files...$(NC)"
	@if command -v jsonnetfmt > /dev/null; then \
		jsonnetfmt -i dashboard.jsonnet helpers.libsonnet grr.jsonnet; \
		echo "$(GREEN)Files formatted$(NC)"; \
	else \
		echo "$(YELLOW)jsonnetfmt not found. Skipping formatting.$(NC)"; \
	fi

docker-build: ## Build Docker image
	@echo "$(GREEN)Building Docker image...$(NC)"
	docker build -t redpanda-ops-dashboard:latest .
	@echo "$(GREEN)Docker image built: redpanda-ops-dashboard:latest$(NC)"

docker-shell: ## Open shell in Docker container
	@echo "$(GREEN)Opening shell in container...$(NC)"
	docker run -it --rm \
		-v $(PWD):/workspace \
		-v $(PWD)/output:/workspace/output \
		-e GRAFANA_URL=$(GRAFANA_URL) \
		-e GRAFANA_TOKEN=$(GRAFANA_TOKEN) \
		redpanda-ops-dashboard:latest /bin/sh

docker-build-dashboard: ## Build dashboard using Docker
	@echo "$(GREEN)Building dashboard in Docker...$(NC)"
	docker run --rm \
		-v $(PWD):/workspace \
		-v $(PWD)/output:/workspace/output \
		redpanda-ops-dashboard:latest make build
	@echo "$(GREEN)Dashboard built in: output/$(NC)"

# Docker Compose targets for testing environment
test-env-up: build ## Start test environment (Prometheus + Grafana) - prompts for credentials
	@echo "$(GREEN)Starting test environment...$(NC)"
	@if [ ! -f .env ]; then \
		echo "$(YELLOW)No .env file found. Please create one from .env.example$(NC)"; \
		echo "Or run: ./start-monitoring.sh"; \
		exit 1; \
	fi
	@mkdir -p grafana/dashboards
	@cp $(DASHBOARD_OUTPUT) grafana/dashboards/ 2>/dev/null || true
	docker-compose up -d
	@echo ""
	@echo "$(GREEN)✓ Test environment started!$(NC)"
	@echo ""
	@echo "Access your services:"
	@echo "  $(BLUE)Grafana:$(NC)    http://localhost:3000 (admin/admin)"
	@echo "  $(BLUE)Prometheus:$(NC) http://localhost:9090"
	@echo ""
	@echo "To view logs: $(YELLOW)make test-env-logs$(NC)"
	@echo "To stop:      $(YELLOW)make test-env-down$(NC)"

test-env-down: ## Stop test environment
	@echo "$(YELLOW)Stopping test environment...$(NC)"
	docker-compose down
	@echo "$(GREEN)Test environment stopped$(NC)"

test-env-restart: ## Restart test environment
	@echo "$(YELLOW)Restarting test environment...$(NC)"
	docker-compose restart
	@echo "$(GREEN)Test environment restarted$(NC)"

test-env-logs: ## Show logs from test environment
	docker-compose logs -f

test-env-status: ## Show status of test environment services
	@echo "$(GREEN)Test Environment Status:$(NC)"
	@docker-compose ps

test-env-clean: test-env-down ## Stop and remove all test environment data
	@echo "$(YELLOW)Cleaning test environment data...$(NC)"
	docker-compose down -v
	@echo "$(GREEN)Test environment cleaned$(NC)"

test-env-setup: ## Interactive setup for test environment
	@./start-monitoring.sh

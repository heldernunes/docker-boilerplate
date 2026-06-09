# ===============================
# Docker Multi-Project Controller
# ===============================

# Paths
REVERSE_PROXY = reverse-proxy/docker-compose.yml
BACKOFFICE    = projects/backoffice-api/docker-compose.yml
FRONTEND      = projects/frontend/docker-compose.yml

# Default target
.DEFAULT_GOAL := help

# -------------------------------
# HELP
# -------------------------------
help:
	@echo ""
	@echo "Available commands:"
	@echo "  make up        - Start all containers"
	@echo "  make down      - Stop all containers"
	@echo "  make restart   - Restart all containers"
	@echo "  make rebuild   - Rebuild and start all containers"
	@echo "  make logs      - Follow logs of all services"
	@echo "  make ps        - Show running containers"
	@echo ""

# -------------------------------
# START
# -------------------------------
up:
	docker compose -f $(REVERSE_PROXY) up -d
	docker compose -f $(BACKOFFICE) up -d
	docker compose -f $(FRONTEND) up -d

# -------------------------------
# STOP
# -------------------------------
down:
	docker compose -f $(FRONTEND) down
	docker compose -f $(BACKOFFICE) down
	docker compose -f $(REVERSE_PROXY) down

# -------------------------------
# RESTART
# -------------------------------
restart: down up

# -------------------------------
# REBUILD
# -------------------------------
rebuild:
	docker compose -f $(REVERSE_PROXY) up -d --build
	docker compose -f $(BACKOFFICE) up -d --build
	docker compose -f $(FRONTEND) up -d --build

# -------------------------------
# LOGS
# -------------------------------
logs:
	docker compose -f $(REVERSE_PROXY) logs -f &
	docker compose -f $(BACKOFFICE) logs -f &
	docker compose -f $(FRONTEND) logs -f

# -------------------------------
# STATUS
# -------------------------------
ps:
	docker ps
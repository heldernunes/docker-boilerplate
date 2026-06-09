# docker-boilerplate

A modular Docker boilerplate for building and scaling multi-service PHP applications. Designed to be reusable across projects, with a shared packages layer, Traefik reverse proxy, and a clean separation between services.

---

## Table of Contents

- [docker-boilerplate](#docker-boilerplate)
  - [Table of Contents](#table-of-contents)
  - [Prerequisites](#prerequisites)
  - [Project Structure](#project-structure)
  - [Architecture Overview](#architecture-overview)
    - [Services \& URLs](#services--urls)
  - [Getting Started](#getting-started)
    - [1. Clone the repository](#1-clone-the-repository)
    - [2. Create the shared Docker network](#2-create-the-shared-docker-network)
    - [3. Add local hostnames](#3-add-local-hostnames)
    - [4. Start all services](#4-start-all-services)
    - [5. Verify](#5-verify)
  - [Makefile Guide](#makefile-guide)
    - [Examples](#examples)
  - [Roadmap](#roadmap)
  - [Contributing](#contributing)

---

## Prerequisites

Make sure you have the following installed before getting started:

- [Docker](https://docs.docker.com/get-docker/) >= 24.x
- [Docker Compose](https://docs.docker.com/compose/install/) >= 2.x
- [Make](https://www.gnu.org/software/make/)

> On macOS, `make` is available via Xcode Command Line Tools: `xcode-select --install`

---

## Project Structure

```
docker-boilerplate/
│
├── projects/
│   ├── backoffice-api/
│   │   ├── app/
│   │   │   └── public/
│   │   │       └── index.php
│   │   ├── nginx/
│   │   │   └── default.conf
│   │   ├── docker-compose.yml
│   │   └── Dockerfile
│   │
│   └── frontend/
│       ├── app/
│       │   └── public/
│       │       └── index.php
│       ├── nginx/
│       │   └── default.conf
│       ├── docker-compose.yml
│       └── Dockerfile
│
├── packages/
│   └── auth-core/
│       ├── src/
│       └── composer.json
│
├── reverse-proxy/
│   └── docker-compose.yml
│
└── Makefile
```

Each service is fully self-contained with its own `Dockerfile`, `docker-compose.yml`, and nginx configuration. The `packages/` directory holds shared libraries that can be mounted into any service.

---

## Architecture Overview

```
Browser
   │
   ▼
Traefik (reverse-proxy)         :80 / :8080 dashboard
   │                │
   ▼                ▼
backoffice-nginx   frontend-nginx       ← dev-network
   │                │
   ▼                ▼
backoffice-php     frontend-php         ← php:8.2-fpm
   │
   ▼
backoffice-mariadb                      ← internal network (isolated)
```

- **Traefik** acts as the single entry point, routing requests by hostname using Docker labels.
- **dev-network** is a shared external Docker network that connects all services to the proxy.
- **internal network** is a private network scoped to backoffice-api, keeping the database isolated from other services.
- **packages/** provides shared code (e.g. `auth-core`) that can be mounted into any service via Composer path repositories.

### Services & URLs

| Service           | URL                         | Description          |
| ----------------- | --------------------------- | -------------------- |
| Backoffice API    | http://backoffice.localhost | PHP backend service  |
| Frontend          | http://frontend.localhost   | PHP frontend service |
| Traefik Dashboard | http://localhost:8080       | Proxy management UI  |

---

## Getting Started

### 1. Clone the repository

```bash
git clone https://github.com/your-username/docker-boilerplate.git
cd docker-boilerplate
```

### 2. Create the shared Docker network

This only needs to be done once:

```bash
docker network create dev-network
```

### 3. Add local hostnames

Add the following entries to your `/etc/hosts` file:

```
127.0.0.1  backoffice.localhost
127.0.0.1  frontend.localhost
```

> On macOS/Linux: `sudo nano /etc/hosts`
> On Windows: edit `C:\Windows\System32\drivers\etc\hosts` as Administrator

### 4. Start all services

```bash
make up
```

### 5. Verify

- Backoffice API → http://backoffice.localhost
- Frontend → http://frontend.localhost
- Traefik Dashboard → http://localhost:8080

---

## Makefile Guide

The `Makefile` at the project root provides a unified interface to manage all services.

| Command        | Description                               |
| -------------- | ----------------------------------------- |
| `make up`      | Start all containers in detached mode     |
| `make down`    | Stop and remove all containers            |
| `make restart` | Stop then start all containers            |
| `make rebuild` | Rebuild images and restart all containers |
| `make logs`    | Follow live logs from all services        |
| `make ps`      | Show status of all running containers     |
| `make help`    | Display all available commands            |

### Examples

```bash
# Start everything
make up

# Rebuild after a Dockerfile change
make rebuild

# Watch logs across all services
make logs

# Full restart
make restart
```

> All commands operate across the reverse proxy, backoffice-api, and frontend simultaneously.

---

## Roadmap

Planned additions to evolve this into a full-featured boilerplate:

- [ ] **Shared auth package** — mount `packages/auth-core` into services via Composer path repository
- [ ] **Node.js auth API** — standalone authentication microservice in `packages/` or `projects/`
- [ ] **Inter-service communication** — backoffice-api calling the auth service over `dev-network`
- [ ] **RabbitMQ** — message broker for async event-driven communication between services
- [ ] **HTTPS support** — Traefik with Let's Encrypt or self-signed certs for local HTTPS
- [ ] **Environment config** — `.env` files per service with Docker Compose variable substitution
- [ ] **Laravel / Symfony scaffold** — drop-in app scaffold for backoffice-api
- [ ] **CI/CD pipeline** — GitHub Actions workflow for build and test

---

## Contributing

Contributions are welcome! To get started:

1. Fork the repository
2. Create a feature branch: `git checkout -b feature/your-feature`
3. Commit your changes: `git commit -m 'add your feature'`
4. Push to the branch: `git push origin feature/your-feature`
5. Open a Pull Request

Please keep PRs focused and include a clear description of what was changed and why.

---

> Built as a reusable foundation for multi-service PHP projects. Extend it, fork it, make it yours.
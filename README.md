*This project has been created as part of the 42 curriculum by ahmed alaoui*

---

# Inception

## Description

Inception is a system administration project from the 42 school curriculum. The goal is to broaden knowledge of system administration by using **Docker** to virtualize a small but complete web infrastructure. Every component of the stack runs inside its own dedicated container, built from scratch using either Alpine Linux or Debian as base images — no pre-built Docker Hub images are allowed for the core services.

The infrastructure is composed of the following mandatory services:

- **NGINX** — Acts as the sole entry point of the infrastructure, configured with TLS (TLSv1.2 or TLSv1.3 only). All HTTP traffic is redirected to HTTPS on port 443.
- **WordPress + php-fpm** — The main web application. WordPress is installed and configured without NGINX bundled inside.
- **MariaDB** — The relational database used by WordPress to store all its data.

Two **Docker volumes** are used to persist data:
- One for the WordPress website files.
- One for the MariaDB database.

All containers communicate through a dedicated **Docker network**, fully isolated from the host network. The entire stack is orchestrated with **Docker Compose** and automated through a **Makefile**.

---

### Docker in This Project

Each service runs in its own container, built from a custom Dockerfile based on Alpine Linux or Debian. No pre-made application images from Docker Hub are used. The containers are networked together through a private bridge network, and persistent data is stored in named Docker volumes mapped to host directories.

---

### Design Choices

#### Virtual Machines vs Docker

```
+-------------------------+-----------------------------+------------------------------+
|        Aspect           |      Virtual Machines       |           Docker             |
+-------------------------+-----------------------------+------------------------------+
| Kernel                  | Full OS + own kernel        | Shares host kernel           |
| Boot time               | Minutes                     | Seconds                      |
| Disk usage              | Gigabytes per VM            | Megabytes per image          |
| Isolation               | Full hardware-level         | Process-level (namespaces)   |
| Use case                | Different OS environments   | Reproducible service stacks  |
+-------------------------+-----------------------------+------------------------------+
```

Docker was chosen because each service (NGINX, WordPress, MariaDB) is a standalone process with predictable dependencies. Docker provides the right level of isolation without the overhead of full virtualization.

---

#### Secrets vs Environment Variables

```
+-------------------------+-----------------------------+------------------------------+
|        Aspect           |          Secrets            |    Environment Variables     |
+-------------------------+-----------------------------+------------------------------+
| Storage                 | Files mounted at runtime    | Injected into container env  |
| Visibility              | Not in docker inspect       | Visible in docker inspect    |
| Security level          | High — not in process env   | Low — exposed in env list    |
| Best for                | Passwords, tokens, keys     | Non-sensitive config values  |
| Docker Compose support  | Native (secrets: block)     | Native (environment: block)  |
+-------------------------+-----------------------------+------------------------------+
```

In this project, **Docker secrets** are used for all sensitive data (database passwords, WordPress admin credentials). Environment variables are reserved for non-sensitive configuration only.

---

#### Docker Network vs Host Network

```
+-------------------------+-----------------------------+------------------------------+
|        Aspect           |    Docker Bridge Network    |        Host Network          |
+-------------------------+-----------------------------+------------------------------+
| Namespace               | Own virtual network         | Shared with host             |
| Service discovery       | By container name (DNS)     | By localhost / host IP       |
| Port exposure           | Explicit and controlled     | All ports directly exposed   |
| Isolation               | Strong                      | None                         |
| Best for                | Multi-service stacks        | Single-service, high perf    |
+-------------------------+-----------------------------+------------------------------+
```

A **custom bridge network** is used. NGINX is the only container that exposes a port externally (443). All internal communication (NGINX -> WordPress, WordPress -> MariaDB) goes through the Docker network using container name resolution.

---

#### Docker Volumes vs Bind Mounts

```
+-------------------------+-----------------------------+------------------------------+
|        Aspect           |       Docker Volumes        |        Bind Mounts           |
+-------------------------+-----------------------------+------------------------------+
| Managed by              | Docker                      | Host filesystem directly     |
| Host path dependency    | No (Docker-managed)         | Yes (tied to a host path)    |
| Portability             | High                        | Low                          |
| Permissions             | Managed by Docker           | Depend on host filesystem    |
| Best for                | Production data persistence | Development (live reload)    |
+-------------------------+-----------------------------+------------------------------+
```

**Docker volumes** are used to persist the WordPress files and the MariaDB database. This ensures data survives container restarts and full rebuilds while remaining portable and managed.

---

### Bonus Services

In addition to the mandatory services, the following bonus features are implemented:

- **Redis Cache** — A Redis in-memory data store configured as a caching layer for WordPress. It reduces the number of database queries and improves response times. Redis was chosen for its native WordPress integration (via the `redis-cache` plugin), minimal configuration overhead, and measurable performance impact.

- **Static Website** — A simple static website (HTML/CSS/JS, no PHP) served by its own dedicated container as a standalone showcase page, separate from the main WordPress stack.

- **Adminer** — A lightweight, single-file database management tool providing a streamlined web interface for managing the MariaDB instance.

<<<<<<< HEAD
- **cAdvisor** (Container Advisor) — A monitoring service that tracks and exports real-time resource usage (CPU, memory, network) for all running containers in the infrastructure.
=======
- **cAdvisor** — A monitoring service that tracks and exports real-time resource usage (CPU, memory, network) for all running containers in the infrastructure.

>>>>>>> refs/remotes/origin/main
---

## Instructions

### Prerequisites

- Docker Engine (>= 24.x)
- Docker Compose plugin (>= 2.x)
- `make`
- Linux system (Debian or Alpine recommended)

### Configuration

1. Clone the repository:

```bash
git clone "LINK"
cd inception
```

2. Copy the environment template and fill in your values:

```bash
cp .env.example .env
```

<<<<<<< HEAD
Edit `.env` to set your domain name (e.g. `your_login.42.fr`) and other non-sensitive variables.
=======
Edit `.env` to set your domain name (e.g. `yourlogin.42.fr`) and other non-sensitive variables.
>>>>>>> refs/remotes/origin/main

3. Create the required secret files inside the `secrets/` directory:

```
secrets/
├── db_password.txt
├── db_root_password.txt
└── wp_admin_password.txt
```

Each file must contain only the secret value with no trailing newline. Use `printf` to be safe:

```bash
printf "your_db_password"       > secrets/db_password.txt
printf "your_root_password"     > secrets/db_root_password.txt
printf "your_wp_admin_password" > secrets/wp_admin_password.txt
```

4. Add your domain to `/etc/hosts` if running locally:

```
<<<<<<< HEAD
127.0.0.1   your_login.42.fr
=======
127.0.0.1   yourlogin.42.fr
>>>>>>> refs/remotes/origin/main
```

### Build and Run

```bash
# Build all images and start the full stack
make

# Stop all containers (data is preserved)
make down

# Stop and remove containers, volumes, and images (full reset)
make fclean

# Rebuild and restart everything from scratch
make re
```

### Access

```
<<<<<<< HEAD
WordPress site         ->  https://your_login.42.fr
WordPress admin panel  ->  https://your_login.42.fr/wp-admin
Static website         ->  https://your_login.42.fr:8080
```
=======
WordPress site         ->  https://ahalaoui.42.fr
WordPress admin panel  ->  https://ahalaoui.42.fr/wp-admin
Static website         ->  https://ahalaoui.42.fr/website
Adminer                ->  https://ahalaoui.42.fr/adminer0
Cadvisor                ->  https://ahalaoui.42.fr/cadvisor

```0
>>>>>>> refs/remotes/origin/main

> The NGINX container uses a self-signed TLS certificate. Your browser will show a
> security warning — this is expected. Accept the exception to proceed.

---

## Resources

### Official Documentation

- Docker Documentation          ->  https://docs.docker.com/
- Docker Compose Reference      ->  https://docs.docker.com/compose/compose-file/
- NGINX Documentation           ->  https://nginx.org/en/docs/
- WordPress Developer Resources ->  https://developer.wordpress.org/
- MariaDB Documentation         ->  https://mariadb.com/kb/en/
- Redis Documentation           ->  https://redis.io/docs/
- WP-CLI                        ->  https://wp-cli.org/

### Articles & Tutorials

- Docker Networking Overview       ->  https://docs.docker.com/network/
- Docker Volumes vs Bind Mounts    ->  https://docs.docker.com/storage/volumes/
- Understanding Docker Secrets     ->  https://docs.docker.com/engine/swarm/secrets/
- TLS Configuration in NGINX       ->  https://nginx.org/en/docs/http/configuring_https_servers.html
  

# DEV_DOC — Developer Documentation

This document is intended for **developers** who want to set up, build, modify, or extend the Inception project from scratch.

---

## 1. Setting Up the Environment from Scratch

### Prerequisites

Make sure the following tools are installed on your system:

| Tool | Minimum Version | Purpose |
|---|---|---|
| Docker Engine | 24.x | Container runtime |
| Docker Compose plugin | 2.x | Multi-container orchestration |
| `make` | any | Build automation |
| `bash` | 5.x | Entrypoint scripts |

> This project is designed for **Linux** (Debian 12 or Alpine 3.x). It has not been tested on macOS or Windows (WSL may work but is not officially supported).

### Repository Structure

```
inception/
├── Makefile
├── .env                        ← Non-sensitive environment variables (not committed)
├── secrets/                    ← Secret files (not committed)
│   ├── db_password.txt
│   ├── db_root_password.txt
│   └── wp_admin_password.txt
└── srcs/
    ├── docker-compose.yml
    └── requirements/
        ├── nginx/
        │   ├── Dockerfile
        │   └── conf/
        │       └── nginx.conf
        ├── wordpress/
        │   ├── Dockerfile
        │   └── tools/
        │       └── docker-entrypoint.sh
        ├── mariadb/
        │   ├── Dockerfile
        │   └── tools/
        │       └── docker-entrypoint.sh
        ├── redis/              ← Bonus
        |   ├── redis.conf
        │   └── Dockerfile
        └── website/            ← Bonus
        |   ├── Dockerfile
        |   └── site/
        |     └── index.html
        └── Adminer/            ← Bonus
        |    ├── adminer.conf
        |    ├── Dockerfile
        |    └── start.sh
        └── Cadvisor/           ← Bonus
             └── Dockerfile
```

### Configuration Files

**`.env`** — Copy from `.env.example` and fill in:

```env
DOMAIN_NAME=your_login.42.fr

# MariaDB
DB_NAME=wordpress
DB_USER=wpuser

# WordPress
WP_TITLE=My Inception Site
WP_ADMIN_USER=admin
WP_ADMIN_EMAIL=admin@your_login.42.fr
WP_USER=editor
WP_USER_EMAIL=editor@your_login.42.fr
```

**`secrets/`** — Create the following files manually:

```bash
mkdir -p secrets
echo "your_db_password"       > secrets/db_password.txt
echo "your_root_password"     > secrets/db_root_password.txt
echo "your_wp_admin_password" > secrets/wp_admin_password.txt
```

> ⚠️ Do **not** add a trailing newline. Use `printf` instead of `echo` if needed:
> ```bash
> printf "your_password" > secrets/db_password.txt
> ```

---

## 2. Building and Launching the Project

### Using the Makefile

The Makefile wraps Docker Compose commands and handles setup tasks (creating volume directories, etc.).

```bash
# Build all images and start the stack (default target)
make

# Stop and remove containers (volumes are preserved)
make down

# Stop containers, remove images and volumes (full reset)
make fclean

# Rebuild everything from scratch
make re
```

### Using Docker Compose directly

From the `srcs/` directory:

```bash
# Build all images
docker compose build

# Start the stack in detached mode
docker compose up -d

# Stop the stack
docker compose down

# Rebuild a single service (e.g., wordpress)
docker compose build wordpress
docker compose up -d --no-deps wordpress
```

---

## 3. Managing Containers and Volumes

### Useful Container Commands

```bash
# List running containers with status
docker compose ps

# Open a shell inside a container
docker compose exec nginx sh
docker compose exec wordpress bash
docker compose exec mariadb bash

# View real-time logs for all services
docker compose logs -f

# View logs for a single service
docker compose logs -f wordpress

# Restart a single service without rebuilding
docker compose restart nginx
```

### Managing Volumes

```bash
# List all Docker volumes
docker volume ls

# Inspect a volume (see its mount path on the host)
docker volume inspect inception_wordpress_data
docker volume inspect inception_mariadb_data

# Remove a volume manually (only when no container is using it)
docker volume rm inception_wordpress_data
```

> Volumes are stored on the host at the path defined in `docker-compose.yml` under the `driver_opts` or `device` field. By default, they are located at:
> ```
> /home/your_login/data/wordpress/
> /home/your_login/data/mariadb/
> ```

### Cleaning Up

```bash
# Remove all stopped containers
docker container prune

# Remove all unused images
docker image prune -a

# Remove all unused volumes (be careful — this deletes data)
docker volume prune

# Full system cleanup (containers, images, volumes, networks)
docker system prune -a --volumes
```

---

## 4. Data Persistence and Storage

### Where Data Is Stored

All persistent data lives in **Docker volumes** mapped to host directories:

| Volume Name | Host Path | Container Mount | Contents |
|---|---|---|---|
| `inception_wordpress_data` | `/home/your_login/data/wordpress` | `/var/www/html` (WordPress container) | WordPress core files, themes, plugins, uploads |
| `inception_mariadb_data` | `/home/your_login/data/mariadb` | `/var/lib/mysql` (MariaDB container) | All database files |

### How Data Persists

- Data in volumes **survives** `docker compose down` and `docker compose restart`.
- Data is **destroyed** only when you explicitly remove the volumes with `docker volume rm` or run `make fclean`.
- The MariaDB entrypoint script checks whether the database already exists before initializing it, preventing duplicate setup on restarts.

### WordPress Initialization

The WordPress entrypoint script (`docker-entrypoint.sh`) uses **wp-cli** to:

1. Wait for MariaDB to be ready.
2. Download the WordPress core if not already present.
3. Create `wp-config.php` using environment variables and secret files.
4. Run the WordPress installer if the database is not yet initialized.
5. Install and activate the Redis cache plugin (bonus).

### MariaDB Initialization

The MariaDB entrypoint script:

1. Initializes the data directory if empty (`mysql_install_db`).
2. Starts MariaDB temporarily without networking.
3. Creates the database, the WordPress user, and sets their password from secret files.
4. Grants the necessary permissions and shuts down the temporary instance.
5. Starts MariaDB normally.

---

## 5. TLS Certificate

The NGINX container uses a **self-signed TLS certificate** generated at build time using `openssl`:

```bash
openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
  -keyout /etc/ssl/private/nginx.key \
  -out /etc/ssl/certs/nginx.crt \
  -subj "/CN=your_login.42.fr"
```

The certificate is generated inside the Dockerfile and embedded into the image. It is valid for 365 days. For a production environment, replace it with a certificate from a trusted CA (e.g., Let's Encrypt).

---

## 6. Adding or Modifying a Service

To add a new service (e.g., Adminer, FTP, a monitoring tool):

1. Create a new directory under `srcs/requirements/your_service/`.
2. Write a `Dockerfile` based on Alpine or Debian (no pre-built application images from Docker Hub).
3. Add the service definition to `srcs/docker-compose.yml`:
   - Connect it to the `inception_network`.
   - Mount volumes if data persistence is needed.
   - Use secrets if credentials are required.
4. Rebuild with `make re`.

# USER_DOC — User Documentation

This document is intended for **end users and administrators** who want to use, access, and manage the Inception stack without needing to understand its internal implementation.

---

## 1. What Services Are Provided?

The Inception stack runs the following services:

| Service | Role | Port |
|---|---|---|
| **NGINX** | Reverse proxy and TLS termination. The only public entry point. | 443 (HTTPS) |
| **WordPress** | The main web application (blog/CMS). | Internal only |
| **MariaDB** | Relational database used by WordPress. | Internal only |
| **Redis** *(bonus)* | In-memory cache layer for WordPress performance. | Internal only |
| **Static Website** *(bonus)* | A standalone static showcase site. | 8080 (or configured) |
| **ADMINER** *(bonus)* | Lightweight web-based database management interface.	8080 (or configured)
| **CADVISOR** *(bonus)* | Real-time resource usage and performance monitoring for containers.8080 (or configured)

All services run inside Docker containers and communicate through an isolated Docker network. Only NGINX (and the static site, if applicable) exposes ports to the outside.

---

## 2. Starting and Stopping the Project

All operations are performed from the **root of the repository** using `make`.

### Start the stack

```bash
make
```

This command builds all Docker images (if not already built) and starts all containers in the background.

### Stop the stack (keep data)

```bash
make down
```

This stops and removes the containers but **preserves all volumes and data** (database, WordPress files).

### Full reset (removes everything)

```bash
make fclean
```

> ⚠️ **Warning**: This removes all containers, images, and **volumes**. All WordPress content and database data will be permanently deleted.

### Check container status

```bash
docker compose ps
```

---

## 3. Accessing the Website and Administration Panel

### WordPress Website

Open your browser and navigate to:

```
https://your_login.42.fr
```

> If you are running the project locally, make sure `your_login.42.fr` is mapped to `127.0.0.1` in your `/etc/hosts` file.

Since NGINX uses a self-signed TLS certificate, your browser will display a security warning. This is expected — proceed by accepting the exception.

### WordPress Administration Panel

```
https://your_login.42.fr/wp-admin
```

Log in with the WordPress admin credentials (see Section 4 below).

### Static Website *(bonus)*

```
https://your_login.42.fr:8080
```

*(Adjust the port if you changed the default configuration.)*

### ADMINER *(bonus)*

```
https://your_login.42.fr/adminer
```

### Cadvisor

```
https://your_login.42.fr/cadvisor
```
---

## 4. Locating and Managing Credentials

All sensitive credentials are stored as **plain text files** inside the `secrets/` directory at the root of the repository. They are mounted into the relevant containers at runtime and are **never exposed** in environment variables or Docker images.

```
secrets/
├── db_password.txt          ← WordPress database user password
├── db_root_password.txt     ← MariaDB root password
└── wp_admin_password.txt    ← WordPress admin panel password
```

The WordPress admin **username** and **email** are defined in the `.env` file.

> 🔒 **Security note**: Never commit the `secrets/` directory or the `.env` file to a public repository. Both are listed in `.gitignore`.

To change a password, edit the corresponding file in `secrets/`, then run:

```bash
make fclean
make
```

This will rebuild the stack with the updated credentials.

---

## 5. Checking That Services Are Running Correctly

### View running containers

```bash
docker compose ps
```

All containers should have a status of `Up`.

### View logs for a specific service

```bash
# NGINX logs
docker compose logs nginx

# WordPress logs
docker compose logs wordpress

# MariaDB logs
docker compose logs mariadb

# Redis logs (bonus)
docker compose logs redis
```

### Follow logs in real time

```bash
docker compose logs -f
```

### Test NGINX and TLS

```bash
curl -k https://your_login.42.fr
```

A successful response will return the WordPress HTML homepage.

### Test the database connection

```bash
docker compose exec mariadb mariadb -u root -p
```

Enter the root password from `secrets/db_root_password.txt` when prompted.

### Test Redis (bonus)

```bash
docker compose exec redis redis-cli ping
```

Expected response: `PONG`

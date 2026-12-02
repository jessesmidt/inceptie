# Developer Documentation

This document explains how to set up, build, run and maintain the Inception project as a developer.

## 1. Set up the environment from scratch

### Prerequisites

- A Linux virtual machine
- Docker Engine and the Docker Compose plugin
- `make`
- `git`

Check the installation:

```bash
docker --version
docker compose version
make --version
```

### Domain name

Point the project domain to the local machine by adding this line to `/etc/hosts`:

```
127.0.0.1   [login].42.fr
```

### Repository layout

```
.
├── Makefile
├── README.md
├── USER_DOC.md
├── DEV_DOC.md
└── srcs/
    ├── .env
    ├── docker-compose.yml
    └── requirements/
        ├── mariadb/         # Dockerfile, config, init script
        ├── nginx/           # Dockerfile, nginx.conf, TLS setup
        └── wordpress/       # Dockerfile, php-fpm config, setup script
```

### Configuration files

**`srcs/.env`** holds all settings, for example:

```
COMMON_NAME=[login].42.fr
MYSQL_DATABASE=wordpress
MYSQL_USER=wpuser
WP_TITLE=Inception
WP_ADMIN_USER=<administrator username>
WP_ADMIN_EMAIL=<email>
WP_USER=<regular user>
WP_USER_EMAIL=<email>
```

Make sure `.env` is listed in `.gitignore`.

## 2. Build and launch the project

### With the Makefile

| Command | What it does |
|---|---|
| `make` | Creates the data directories, builds the images and starts the stack (`docker compose up -d --build`). |
| `make down` | Stops and removes the containers and network. Volumes and data are kept. |
| `make clean` | Stops the stack and removes containers, networks and images. |
| `make fclean` | Same as `clean`, and also removes the volumes and the data on the host. |
| `make re` | `fclean` followed by `make`. |

### With Docker Compose directly

Run from the repository root:

```bash
docker compose -f srcs/docker-compose.yml --env-file srcs/.env up -d --build
docker compose -f srcs/docker-compose.yml down
```

## 3. Manage containers and volumes

### Containers

```bash
docker ps                          # running containers
docker ps -a                       # all containers, including stopped ones
docker logs -f <container>         # follow a container's logs
docker exec -it <container> sh     # open a shell inside a container (use bash if installed)
docker restart <container>         # restart one container
docker compose -f srcs/docker-compose.yml ps   # status of the stack's services
```

### Images and networks

```bash
docker images                      # list images
docker network ls                  # list networks
docker network inspect <network>   # see which containers are attached
```

### Volumes

```bash
docker volume ls                   # list volumes
docker volume inspect <volume>     # shows where the data lives on the host
docker volume rm <volume>          # remove a volume (data is lost)
```

### Useful checks

```bash
# Is MariaDB reachable and does the database exist?
docker exec -it mariadb mysql -u root -p -e "SHOW DATABASES;"

# Check the TLS setup of NGINX
openssl s_client -connect [login].42.fr:443 -tls1_2
openssl s_client -connect [login].42.fr:443 -tls1_3
```

## 4. Where data is stored and how it persists

Two volumes keep the data outside the containers:

| Volume | Container path | Host path | Content |
|---|---|---|---|
| Database | `/var/lib/mysql` | `/home/[login]/data/mariadb` | MariaDB data files |
| Website | `/var/www/html` | `/home/[login]/data/wordpress` | WordPress files, themes, plugins, uploads |

How persistence works:

- Containers are disposable. Removing or rebuilding one does not delete the volumes, so the database and the website survive `make down`, `make re`-style rebuilds of images, and VM reboots.
- The setup scripts check whether the database and the WordPress installation already exist before initialising, so restarting the stack never overwrites existing data.
- Data is only deleted when the volumes or the host directories are removed explicitly, for example with `make fclean`.

To start completely fresh, run `make fclean` and then `make`.
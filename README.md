*This project has been created as part of the 42 curriculum by \<jsmidt>.*

# Inception

## Description

Inception is a system administration project from the 42 curriculum. The goal is to build a small but complete web infrastructure using **Docker** and **Docker Compose**, inside a virtual machine, with every service running in its own container built from our own Dockerfiles (no pre-built images are allowed, apart from the base OS image).

The stack is made of three services:

| Service | Role |
|---|---|
| **NGINX** | The web server. It is the only way in from outside: it accepts secure (HTTPS) connections on port 443 and passes requests to WordPress |
| **WordPress + PHP-FPM** | The website itself. PHP-FPM runs the PHP code, NGINX forwards requests to it. |
| **MariaDB** | The database used by WordPress. |

Persistent data is stored in two volumes (the WordPress database and the WordPress website files), and the containers talk to each other over a dedicated Docker network. Each container restarts automatically if it crashes.

### Project description: Docker and sources included

**Docker usage.** Each service has its own `Dockerfile` that starts from a minimal base Debian image, (the penultimate stable version) and installs only what the service needs. `docker-compose.yml` ties everything together: it builds the images, creates the network and volumes, injects configuration and secrets, and defines the startup order and restart policy. A `Makefile` at the root wraps the Compose commands.

**Sources included in the project.**

```
.
├── Makefile
├── README.md
└── srcs/
    ├── .env / .env.example  # domain, DB name, usernames, passwords
    ├── docker-compose.yml
    └── requirements/
        ├── mariadb/         # Dockerfile, config, init script
        ├── nginx/           # Dockerfile, nginx.conf, TLS setup
        └── wordpress/       # Dockerfile, php-fpm config, setup script (wp-cli)
```

**Main design choices.**

- One process per container, run as PID 1 in the foreground (no `tail -f`, `sleep infinity` or similar hacks), so signals are handled properly and the container stops cleanly.
- NGINX is the single public entrypoint (port 443, TLS only). MariaDB and PHP-FPM are only reachable inside the Docker network.
- Setup scripts are idempotent: they check whether the database / WordPress installation already exists before initialising, so restarting the stack never overwrites data.
- Credentials are kept out of the images and out of Git.

### Comparisons

#### Virtual Machines vs Docker

| | Virtual Machine | Docker |
|---|---|---|
| Isolation | Full OS with its own kernel, isolated by a hypervisor | Processes isolated through kernel namespaces and cgroups, **sharing the host kernel** |
| Size | Gigabytes | Megabytes to a few hundred MB |
| Startup time | +/- 1 minute | Seconds or less |
| Resource usage | Heavy (each VM reserves RAM/CPU for a full OS) | Light (only what the process uses) |
| Portability | Disk images, hypervisor-dependent | Images run anywhere a container runtime exists |
| Best for | Strong isolation, running different OSes/kernels | Packaging and deploying single applications reproducibly |

In this project, a VM hosts the whole environment, and Docker splits the application into small, reproducible, independently rebuildable services inside it.

#### Secrets vs Environment Variables

| | Environment variables | Docker secrets |
|---|---|---|
| Storage | Part of the container's environment; visible via `docker inspect`, `/proc`, and often leaked in logs or child processes | Mounted as files (in `/run/secrets/`) in memory-backed storage, only in the containers that need them |
| Good for | Non-sensitive configuration (domain name, DB name, usernames) | Passwords, API keys, certificates |
| Risk | Easy to leak accidentally | Much lower exposure |

In this project, I have chosen not to work with secrets and everything is stored in an evironment file.
#### Docker Network vs Host Network

| | Docker network (bridge) | Host network |
|---|---|---|
| Isolation | Containers get their own network namespace and private IPs | Container shares the host's network stack directly |
| Service discovery | Containers reach each other by service name via Docker's internal DNS | No isolation, services use the host's ports |
| Exposure | Only explicitly published ports are reachable from outside | Every port the container opens is exposed on the host |
| Port conflicts | Avoided, ports are mapped | Possible, ports are shared with the host |

A custom bridge network is used here: NGINX is the only container with a published port (443), and WordPress and MariaDB are reachable only by their service names inside the network. `network: host` and `links` are not used.

#### Docker Volumes vs Bind Mounts

| | Docker volumes | Bind mounts |
|---|---|---|
| Managed by | Docker (stored under Docker's own directory) | The user (any host path) |
| Portability | Independent of the host's directory layout | Depends on the host's filesystem structure |
| Permissions | Handled by Docker | Depend on host ownership and permissions |
| Best for | Persistent application data (databases) | Sharing source code or config from the host during development |

Named volumes are used for the WordPress database and website files, so data survives container removal and rebuilds. The data is stored on the host under `/home/[login]/data/`, as required by the subject.

## Instructions

### Prerequisites

- A Linux virtual machine (preferably Debian 12 (Bookworm))
- Docker Engine and Docker Compose plugin
- `make`
- The domain name pointing to your local IP: add this line to `/etc/hosts`:

  ```
  127.0.0.1   [login].42.fr
  ```

### Setup

1. Clone the repository:

   ```bash
   git clone <repository-url> inception
   cd inception
   ```

2. Create and fill-in `srcs/.env` (domain name, database name, usernames, passwords).

### Build and run

```bash
make          # build the images and start the stack
make down     # stop the containers
make clean    # stop and remove containers, networks and images
make fclean   # also remove volumes and persistent data
make re       # rebuild everything from scratch
```

Once the stack is up, open `https://[login].42.fr` in the virtual machine's browser. The certificate is self-signed, so the browser will show a warning that you need to accept. The WordPress admin panel is at `https://[login].42.fr/wp-admin`.

## Resources

### References

- [The Linux Process Journey: PID 1 (init)](https://medium.com/@boutnaru/the-linux-process-journey-pid-1-init-60765a069f17)
- [Docker Networking (Edureka)](https://medium.com/edureka/docker-networking-1a7d65e89013)
- [What is a container? (Docker)](https://www.docker.com/resources/what-container/)
- [BuildKit (Docker docs)](https://docs.docker.com/build/buildkit/)
- [Docker DNS (Docker docs)](https://docs.docker.com/engine/network/)
- [Build secrets (Docker docs)](https://docs.docker.com/build/building/secrets/)
- [NGINX](https://nginx.org/en/) and [NGINX documentation](https://nginx.org/en/docs/)
- [PHP-FPM configuration (PHP manual)](https://www.php.net/manual/en/install.fpm.configuration.php)
- [How to use the official NGINX Docker image (Docker blog)](https://www.docker.com/blog/how-to-use-the-official-nginx-docker-image/)
- [Containers in Visual Studio Code](https://code.visualstudio.com/docs/containers/overview)
- [Docker tutorial (Microsoft Learn)](https://learn.microsoft.com/en-us/visualstudio/docker/tutorials/docker-tutorial)
- [How to install and use Docker on Ubuntu 20.04 (DigitalOcean)](https://www.digitalocean.com/community/tutorials/how-to-install-and-use-docker-on-ubuntu-20-04)
- [Wht is TLS? (Wikipedia)](https://en.wikipedia.org/wiki/Transport_Layer_Security)

### Other Inception write-ups consulted

- [azedineouhadou/inception-42](https://github.com/azedineouhadou/inception-42)
- [waltergcc/42-inception](https://github.com/waltergcc/42-inception), including its [Dockerfile section](https://github.com/waltergcc/42-inception/tree/main#121-dockerfile)

### Use of AI

AI was used as a support tool for the following tasks:

- explaining concepts such as PID 1, Docker networking and secrets
- reviewing configuration files, or debugging specific errors
- drafting, structuring and writing this README

All code and configuration were written, tested and understood by the project author.

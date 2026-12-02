# User Documentation

This document explains how to use the Inception stack as an end user or administrator. No Docker knowledge is required beyond running a few commands.

## 1. What services are provided

The stack runs a WordPress website made of three services, each in its own container:

| Service | What it does for you |
|---|---|
| **NGINX** | The web server. It is the only entry point and serves the site securely over HTTPS (port 443). |
| **WordPress (PHP-FPM)** | The website and its administration panel. |
| **MariaDB** | The database where the site's content, users and settings are stored. It is not reachable from outside. |

## 2. Start and stop the project

All commands are run in the terminal, from the root of the repository (default location: ~/inception), on the virtual machine.

| Action | Command |
|---|---|
| Build and start everything | `make` |
| Stop the containers (data is kept) | `make down` |
| Stop and remove containers, networks and images | `make clean` |
| Remove everything including stored data | `make fclean` |
| Rebuild from scratch | `make re` |

> **Warning:** `make fclean` deletes the website data and the database. Only use it if you want a fresh start.

The containers are configured to restart automatically if they crash and when the virtual machine reboots, so after a reboot the site normally comes back by itself.

## 3. Access the website and the administration panel

1. Make sure your machine resolves the domain name. The line below must be in `/etc/hosts`:

   ```
   127.0.0.1   [login].42.fr
   ```

2. Open the website: **https://[login].42.fr**
3. Open the administration panel: **https://[login].42.fr/wp-admin**

The certificate is self-signed, so your browser will show a security warning the first time. This is expected: accept the warning to continue. The connection is still encrypted.

Only HTTPS (port 443) is available. `http://` will redirect to `https://`.

## 4. Locate and manage credentials

Credentials are stored in the .env file, at the root of the repository:


`srcs/.env` domain name, database name, usernames, passwords, WordPress site title and emails.

Good practice:

- Never commit the `.git` file or other sensitive information to Git.
- To change a password, edit the matching file in `.env`. The change only applies to a freshly initialised stack: for an existing install, also change the password inside WordPress (Users > Profile) or MariaDB, or run `make fclean` followed by `make` to start over (this deletes all data).
- The WordPress site has an administrator account and a regular user account. Their usernames and passwords are defined in `srcs/.env`. The administrator username must not contain "admin" or "administrator".

## 5. Check that the services are running correctly

**List the containers.** All three should show as `Up`:

```bash
docker ps
```

You should see the nginx, wordpress and mariadb containers.

**Check the website.** Open `https://[login].42.fr`. The WordPress site should load.

**Check the logs of a service** if something looks wrong:

```bash
docker logs <container_name>
```

**Check that only HTTPS is exposed:**

```bash
docker ps --format "table {{.Names}}\t{{.Ports}}"
```

Only the NGINX container should publish a port (`443`).

**Check that containers restart on boot or crash:**

```bash
docker inspect <container_name> --format '{{.HostConfig.RestartPolicy.Name}}'
```

**If a service is down:** run `make down` and then `make`. If the problem persists, check the logs as shown above.

# Docker Black Belt Checkpoint

Complete implementation and reproducible guide for the **Show your Black belt expertise with docker** checkpoint.

## Repository Structure

- `01-docker-basics/` — Docker CLI basics with `nginx:latest`
- `02-python-dockerfile/` — Custom Python 3.12 Flask image (`my-python-app:v1`)
- `03-volumes-mysql/` — Persistent MySQL storage using named Docker volumes
- `04-networking/` — Custom bridge network (`internal-net`) & container-to-container DNS communication
- `05-docker-compose/` — Multi-container Flask backend + Nginx reverse proxy

---

## 1. Docker Basics & CLI (`01-docker-basics/`)

Pull `nginx`, run it in detached mode on port `8080:80`, inspect `/usr/share/nginx/html`, restart, and clean up:

```bash
docker pull nginx:latest
docker run -d --name web-nginx -p 8080:80 nginx:latest
docker exec web-nginx ls -la /usr/share/nginx/html
docker exec web-nginx cat /usr/share/nginx/html/index.html
docker restart web-nginx
curl -I http://localhost:8080
docker rm -f web-nginx
docker rmi nginx:latest
```

---

## 2. Docker Images & Dockerfiles (`02-python-dockerfile/`)

Build and run the custom `my-python-app:v1` image based on `python:3.12-slim`:

```bash
cd 02-python-dockerfile
docker build -t my-python-app:v1 .
docker run -d --name python-app -p 5000:5000 my-python-app:v1
curl http://localhost:5000
docker history my-python-app:v1
docker rm -f python-app
```

---

## 3. Docker Volumes & Storage (`03-volumes-mysql/`)

Persist MySQL data across container recreation using a named volume `mysql-data`:

```bash
cd 03-volumes-mysql
docker volume create mysql-data

docker run -d --name mysql-tp \
  -e MYSQL_ROOT_PASSWORD=rootpass \
  -e MYSQL_DATABASE=tp_db \
  -v mysql-data:/var/lib/mysql \
  mysql:8.0

# Wait ~20s for MySQL to initialize, then create table & insert data
docker exec -i mysql-tp mysql -uroot -prootpass tp_db < init.sql
docker exec mysql-tp mysql -uroot -prootpass -e "USE tp_db; SELECT * FROM students;"

# Remove container and recreate with the same volume
docker rm -f mysql-tp
docker run -d --name mysql-tp-restored \
  -e MYSQL_ROOT_PASSWORD=rootpass \
  -e MYSQL_DATABASE=tp_db \
  -v mysql-data:/var/lib/mysql \
  mysql:8.0

# Verify data persisted
docker exec mysql-tp-restored mysql -uroot -prootpass -e "USE tp_db; SELECT * FROM students;"
```

---

## 4. Docker Networking (`04-networking/`)

Create a custom bridge network `internal-net` and test container-to-container communication by container name:

```bash
docker network create --driver bridge internal-net
docker run -d --name web-server --network internal-net nginx:alpine
docker run -d --name client-box --network internal-net alpine:latest sleep 3600

docker exec client-box apk add --no-cache curl
docker exec client-box ping -c 3 web-server
docker exec client-box curl -I http://web-server

docker rm -f web-server client-box
docker network rm internal-net
```

---

## 5. Docker Compose (`05-docker-compose/`)

Run the Flask backend behind an Nginx reverse proxy on a shared bridge network (`app-network`):

```bash
cd 05-docker-compose
cp .env.example .env
docker compose up -d --build
```

Verify in browser or via `curl`:

```bash
curl http://localhost:8080
curl http://localhost:8080/health
```

Inspect running services and logs:

```bash
docker compose ps
docker compose logs -f
```

Stop and clean up:

```bash
docker compose down
```

### Base Images Used (Docker Hub)
- `nginx:latest` & `nginx:1.27-alpine` & `nginx:alpine`
- `python:3.12-slim`
- `mysql:8.0`
- `alpine:latest`

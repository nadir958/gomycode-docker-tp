# Docker TP - Black Belt Checkpoint

Mes notes et fichiers pour le TP Docker.

## Structure
- `01-docker-basics/` : commandes de base avec nginx
- `02-python-dockerfile/` : image python (`my-python-app:v1`)
- `03-volumes-mysql/` : persistance MySQL avec volume
- `04-networking/` : réseau bridge `internal-net`
- `05-docker-compose/` : backend Flask + reverse proxy Nginx

---

## 1. Docker Basics & CLI (`01-docker-basics/`)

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

```bash
cd 03-volumes-mysql
docker volume create mysql-data

docker run -d --name mysql-tp \
  -e MYSQL_ROOT_PASSWORD=rootpass \
  -e MYSQL_DATABASE=tp_db \
  -v mysql-data:/var/lib/mysql \
  mysql:8.0

# attendre quelques secondes que MySQL démarre
docker exec -i mysql-tp mysql -uroot -prootpass tp_db < init.sql
docker exec mysql-tp mysql -uroot -prootpass -e "USE tp_db; SELECT * FROM students;"

# suppression du conteneur et recréation avec le même volume
docker rm -f mysql-tp
docker run -d --name mysql-tp-restored \
  -e MYSQL_ROOT_PASSWORD=rootpass \
  -e MYSQL_DATABASE=tp_db \
  -v mysql-data:/var/lib/mysql \
  mysql:8.0

# vérification que les données sont toujours là
docker exec mysql-tp-restored mysql -uroot -prootpass -e "USE tp_db; SELECT * FROM students;"
```

---

## 4. Docker Networking (`04-networking/`)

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

```bash
cd 05-docker-compose
cp .env.example .env
docker compose up -d --build
```

Tester ensuite :
```bash
curl http://localhost:8080
curl http://localhost:8080/health
docker compose ps
docker compose logs -f
```

Pour arrêter :
```bash
docker compose down
```

Images utilisées (Docker Hub) : `nginx:latest`, `nginx:1.27-alpine`, `nginx:alpine`, `python:3.12-slim`, `mysql:8.0`, `alpine:latest`.

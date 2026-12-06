#!/usr/bin/env bash
set -e

# 1. Pull the official nginx image from Docker Hub
docker pull nginx:latest

# 2. Run nginx in detached mode, mapping host port 8080 to container port 80
docker run -d --name web-nginx -p 8080:80 nginx:latest

# 3. Inspect /usr/share/nginx/html inside the running container
docker exec web-nginx ls -la /usr/share/nginx/html
docker exec web-nginx cat /usr/share/nginx/html/index.html

# 4. Restart the container and confirm it is running and config is retained
docker restart web-nginx
docker ps --filter "name=web-nginx"
curl -I http://localhost:8080

# 5. Clean up: stop/remove container and remove image
docker rm -f web-nginx
docker rmi nginx:latest

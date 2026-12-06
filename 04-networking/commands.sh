#!/usr/bin/env bash
set -e

# 1. Create a custom user-defined bridge network
docker network create --driver bridge internal-net

# 2. Launch two containers on internal-net
docker run -d --name web-server --network internal-net nginx:alpine
docker run -d --name client-box --network internal-net alpine:latest sleep 3600

# 3. Install curl in alpine client and test DNS resolution (ping by container name)
docker exec client-box apk add --no-cache curl
docker exec client-box ping -c 3 web-server

# 4. Curl the web-server from client-box by container name
docker exec client-box curl -I http://web-server

# 5. Clean up
docker rm -f web-server client-box
docker network rm internal-net

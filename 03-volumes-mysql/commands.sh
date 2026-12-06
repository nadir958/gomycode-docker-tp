#!/usr/bin/env bash
set -e

# 1. Create a named Docker volume
docker volume create mysql-data

# 2. Run MySQL container with the mounted volume and environment variables
docker run -d \
  --name mysql-tp \
  -e MYSQL_ROOT_PASSWORD=rootpass \
  -e MYSQL_DATABASE=tp_db \
  -v mysql-data:/var/lib/mysql \
  mysql:8.0

echo "Waiting for MySQL to initialize..."
sleep 20

# 3. Connect, create a table, and insert data
docker exec -i mysql-tp mysql -uroot -prootpass tp_db < init.sql

# Verify inserted data
docker exec mysql-tp mysql -uroot -prootpass -e "USE tp_db; SELECT * FROM students;"

# 4. Stop and remove the container (volume remains intact)
docker rm -f mysql-tp

# 5. Start a new MySQL container with the same volume
docker run -d \
  --name mysql-tp-restored \
  -e MYSQL_ROOT_PASSWORD=rootpass \
  -e MYSQL_DATABASE=tp_db \
  -v mysql-data:/var/lib/mysql \
  mysql:8.0

sleep 10

# 6. Verify data persisted
docker exec mysql-tp-restored mysql -uroot -prootpass -e "USE tp_db; SELECT * FROM students;"

# Clean up
docker rm -f mysql-tp-restored
docker volume rm mysql-data

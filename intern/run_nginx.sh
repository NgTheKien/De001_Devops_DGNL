#!/bin/sh
# Trang tinh bang Nginx, cong 8081, gan intern/site chi doc
DIR=$(cd "$(dirname "$0")" && pwd)

docker rm -f web-tinh >/dev/null 2>&1 || true

docker run -d \
  --name web-tinh \
  --restart unless-stopped \
  -p 8081:80 \
  -v "$DIR/site:/usr/share/nginx/html:ro" \
  nginx:1.27-alpine

#!/bin/bash
# 一键部署脚本：拉取代码 -> 构建镜像 -> 重启容器
set -e

cd "$(dirname "$0")"

# 读取 .env 里的环境变量（DJANGO_SECRET_KEY）
if [ -f .env ]; then
    set -a
    source .env
    set +a
fi

echo "===== 01 拉取代码 ====="
git fetch --all
git reset --hard origin/main

echo "===== 02 构建镜像 ====="
docker build -t django-demo:latest .

echo "===== 03 重启容器 ====="
docker stop django-demo 2>/dev/null || true
docker rm django-demo 2>/dev/null || true
docker run -d \
    -p 8000:8000 \
    --name django-demo \
    -e DJANGO_SECRET_KEY="$DJANGO_SECRET_KEY" \
    django-demo:latest

echo "部署完成，访问 http://127.0.0.1:8000/"

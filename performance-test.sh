#!/bin/bash
set -e
echo "=== Dockerfile 성능 비교 ==="
docker system prune -f >/dev/null 2>&1 || true

echo "[1] 비효율적 Dockerfile 빌드..."
time docker build -f Dockerfile.bad -t bad-test .

echo "[2] 최적화 Dockerfile 빌드..."
time docker build -f Dockerfile.good -t good-test .

echo "[3] 멀티스테이지 Dockerfile 빌드..."
time docker build -f multi-stage.dockerfile -t multi-test .

echo ""
echo "=== 이미지 크기 비교 ==="
docker images | grep -E "(bad-test|good-test|multi-test)" | awk '{print $1, $2, $7}'

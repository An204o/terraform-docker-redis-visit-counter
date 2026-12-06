#!/usr/bin/env bash
# Persistence test: counter must survive deleting and recreating the Redis container.
set -euo pipefail
URL="${URL:-http://127.0.0.1:8080}"
cd "$(dirname "$0")"

get() { curl -fsS "$URL/$1" | python3 -c 'import sys,json;print(json.load(sys.stdin)["visits"])'; }

echo "== health =="; curl -fsS "$URL/health"; echo
echo "== name-based comms: app -> redis =="
docker exec app python -c "import redis;print('PING via hostname redis:',redis.Redis(host='redis').ping())"

for _ in 1 2 3 4 5; do curl -fsS "$URL/" >/dev/null; done
BEFORE=$(get count); echo "counter before: $BEFORE"
[ "$BEFORE" -ge 5 ]

echo "== removing redis container (volume stays) =="
docker rm -f redis >/dev/null
terraform apply -auto-approve -no-color | tail -3

for _ in $(seq 1 20); do curl -fsS "$URL/health" >/dev/null 2>&1 && break; sleep 1; done
AFTER=$(get count); echo "counter after recreate: $AFTER"
[ "$AFTER" -eq "$BEFORE" ] && echo "PASS: counter preserved" || { echo "FAIL"; exit 1; }

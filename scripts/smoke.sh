#!/usr/bin/env bash
# Starts the server in Compose, calls it, restarts it, and stops the stack again.
set -euo pipefail

port="${APP_PORT:-8080}"
base="http://localhost:${port}"

docker compose up -d --build --wait
trap 'docker compose down' EXIT

fail() { echo "smoke test failed: $1" >&2; docker compose logs server >&2; exit 1; }

[ "$(curl -fsS "$base/health/live")" = "ok" ] || fail "/health/live did not return ok"

schedule="$(curl -fsS "$base/api/retry-schedule?attempts=3&jitter=none")"
[ "$schedule" = '{"jitter":"none","delaysMs":[500,1000,2000]}' ] || fail "unexpected schedule: $schedule"

status="$(curl -s -o /dev/null -w '%{http_code}' "$base/api/retry-schedule?attempts=0")"
[ "$status" = "400" ] || fail "a bad request returned $status, not 400"

docker compose restart server >/dev/null
docker compose up -d --wait >/dev/null
[ "$(curl -fsS "$base/health/live")" = "ok" ] || fail "not live after a restart"

echo "smoke test passed: health, schedule, bad request and restart all behave"

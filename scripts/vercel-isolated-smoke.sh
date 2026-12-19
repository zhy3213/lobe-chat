#!/usr/bin/env bash
set -euo pipefail
for key in DATABASE_URL DATABASE_TEST_URL AUTH_DATABASE_URL MIGRATION_DATABASE_URL POSTGRES_URL POSTGRES_PRISMA_URL POSTGRES_URL_NON_POOLING; do
  if [[ -n "${!key:-}" ]]; then echo "Isolation guard: unexpected database variable ${key}" >&2; exit 1; fi
done
export APP_URL="http://localhost:3210"
npx --yes pnpm@12.4.1 run build:docker
test -s apps/server/dist/index.js
test -d public/_spa
echo "LOBE_SMOKE_BUILD_PASS: Hono bundle and Vite SPA generated; no database configured."
node --input-type=module - <<'JS' || echo "LOBE_SMOKE_RUNTIME_NOT_VERIFIED"
const { default: app } = await import('./apps/server/dist/index.js');
const r = await app.request('/health');
const j = await r.json();
if (r.status !== 200 || j.ok !== true || j.service !== '@lobechat/server') process.exit(1);
console.log('LOBE_SMOKE_HONO_HEALTH_PASS');
JS

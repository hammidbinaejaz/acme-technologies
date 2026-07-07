#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
KEY="${KEY:-$ROOT/acme-key.pem}"
HOST="${HOST:-ec2-user@13.232.53.113}"
APP_DIR="~/acme-app"

chmod 400 "$KEY"
scp -i "$KEY" "$ROOT/application/app.js" "$HOST:$APP_DIR/app.js"
ssh -i "$KEY" "$HOST" "cd $APP_DIR && npm install mysql2 && pm2 restart acme-app && sleep 2 && pm2 logs acme-app --lines 20 --nostream"

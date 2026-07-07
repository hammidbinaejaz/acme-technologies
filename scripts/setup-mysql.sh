#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
KEY="${KEY:-$ROOT/acme-key.pem}"
HOST="ec2-user@13.232.53.113"
APP_DIR="/home/ec2-user/acme-app"

chmod 400 "$KEY"

echo "==> Copying app.js to EC2..."
scp -o ConnectTimeout=30 -i "$KEY" "$ROOT/application/app.js" "$HOST:$APP_DIR/app.js"

echo "==> Installing mysql2, restarting PM2, testing..."
ssh -o ConnectTimeout=30 -i "$KEY" "$HOST" bash -s << 'REMOTE'
set -euo pipefail
cd ~/acme-app

npm install mysql2
pm2 restart acme-app
sleep 2
pm2 logs acme-app --lines 20 --nostream
curl -s http://localhost:3000/health && echo ""
curl -s http://localhost:3000/db && echo ""
REMOTE

echo "==> Public tests ---"
curl -s http://13.232.53.113/health && echo ""
curl -s http://13.232.53.113/db && echo ""

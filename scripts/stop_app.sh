#!/bin/bash
set -e

echo "Stopping application..."

# Stop the app if it's running via pm2
if command -v pm2 &> /dev/null; then
  pm2 stop aws-pipeline-demo 2>/dev/null || true
  pm2 delete aws-pipeline-demo 2>/dev/null || true
fi

# Fallback: kill any node process on port 3000
if lsof -i :3000 &> /dev/null; then
  echo "Killing process on port 3000..."
  fuser -k 3000/tcp 2>/dev/null || true
fi

echo "Application stopped"

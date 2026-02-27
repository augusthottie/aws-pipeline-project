#!/bin/bash
set -e

echo "Starting application..."

cd /home/ec2-user/app

# Set environment variables
export NODE_ENV=production
export PORT=3000
export DEPLOYED_AT=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
export DEPLOYMENT_ID=${DEPLOYMENT_ID:-"manual"}
export DEPLOYMENT_GROUP_NAME=${DEPLOYMENT_GROUP_NAME:-"local"}

# Start with pm2 for process management and auto-restart
pm2 start src/server.js \
  --name aws-pipeline-demo \
  --env production \
  -- --port 3000

# Save pm2 process list so it survives reboot
pm2 save

# Set up pm2 to start on boot
pm2 startup systemd -u ec2-user --hp /home/ec2-user 2>/dev/null || true

echo "Application started on port 3000"

#!/bin/bash
set -e

echo "Running after_install..."

cd /home/ec2-user/app

# Install production dependencies only
echo "Installing npm dependencies..."
npm ci --production

# Set ownership
chown -R ec2-user:ec2-user /home/ec2-user/app

echo "after_install completed"

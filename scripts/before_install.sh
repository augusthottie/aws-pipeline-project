#!/bin/bash
set -e

echo "Running before_install..."

# Clean up old deployment (but not the directory itself)
if [ -d /home/ec2-user/app ]; then
  echo "Cleaning previous deployment..."
  rm -rf /home/ec2-user/app/*
fi

# Ensure the app directory exists
mkdir -p /home/ec2-user/app

# Install Bun if not present
if ! command -v bun &> /dev/null; then
  echo "Installing Bun..."
  curl -fsSL https://bun.sh/install | bash
  # Make bun available system-wide
  ln -sf /root/.bun/bin/bun /usr/local/bin/bun
fi

# Install pm2 globally for process management
if ! command -v pm2 &> /dev/null; then
  echo "Installing pm2..."
  # pm2 still needs npm/node — Bun can run the app but pm2 manages the process
  if ! command -v node &> /dev/null; then
    curl -fsSL https://rpm.nodesource.com/setup_18.x | bash -
    yum install -y nodejs
  fi
  npm install -g pm2
fi

echo "before_install completed"
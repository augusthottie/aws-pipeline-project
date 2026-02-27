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

# Install Node.js if not present (Amazon Linux 2023)
if ! command -v node &> /dev/null; then
  echo "Installing Node.js 18..."
  curl -fsSL https://rpm.nodesource.com/setup_18.x | bash -
  yum install -y nodejs
fi

# Install pm2 globally for process management
if ! command -v pm2 &> /dev/null; then
  echo "Installing pm2..."
  npm install -g pm2
fi

echo "before_install completed"

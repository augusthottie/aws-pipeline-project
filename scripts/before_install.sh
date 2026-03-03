#!/bin/bash
set -e

echo "Running before_install..."

if [ -d /home/ec2-user/app ]; then
  echo "Cleaning previous deployment..."
  rm -rf /home/ec2-user/app/*
fi

mkdir -p /home/ec2-user/app

if ! command -v bun &> /dev/null; then
  echo "Installing Bun..."
  curl -fsSL https://bun.sh/install | bash
  ln -sf /root/.bun/bin/bun /usr/local/bin/bun
fi

if ! command -v pm2 &> /dev/null; then
  echo "Installing pm2..."
  if ! command -v node &> /dev/null; then
    curl -fsSL https://rpm.nodesource.com/setup_18.x | bash -
    yum install -y nodejs
  fi
  npm install -g pm2
fi

echo "before_install completed"
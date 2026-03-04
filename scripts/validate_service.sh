#!/bin/bash
set -e

echo "Simulating deployment validation failure"
exit 1

echo "Validating service..."

sleep 5

RESPONSE=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:3000/health)

if [ "$RESPONSE" == "200" ]; then
  echo "Health check passed! (HTTP $RESPONSE)"
  exit 0
else
  echo "Health check FAILED! (HTTP $RESPONSE)"
  exit 1
fi
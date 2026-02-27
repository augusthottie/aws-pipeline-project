#!/bin/bash
set -e

echo "Validating service..."

# Wait for the app to be ready
sleep 5

# Hit the health endpoint
RESPONSE=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:3000/health)

if [ "$RESPONSE" == "200" ]; then
  echo "Health check passed! (HTTP $RESPONSE)"
  exit 0
else
  echo "Health check FAILED! (HTTP $RESPONSE)"
  exit 1
fi

#!/bin/bash
set -e

IMAGE=$1
SERVICE_NAME="myapp"
HEALTH_ENDPOINT="http://localhost:3000/health"

echo "Deploying $IMAGE..."

# Store current version for rollback
CURRENT=$(docker ps --filter name=$SERVICE_NAME --format '{{.Image}}')

# Deploy new version
docker pull $IMAGE
docker stop $SERVICE_NAME || true
docker rm $SERVICE_NAME || true
docker run -d --name $SERVICE_NAME -p 3000:3000 $IMAGE

# Wait for health check
echo "Waiting for health check..."
for i in {1..30}; do
  if curl -f $HEALTH_ENDPOINT > /dev/null 2>&1; then
    echo "✓ Deployment successful"
    exit 0
  fi
  echo "Waiting... ($i/30)"
  sleep 2
done

# Health check failed - rollback
echo "✗ Health check failed - rolling back"
docker stop $SERVICE_NAME
docker rm $SERVICE_NAME
if [ ! -z "$CURRENT" ]; then
  docker run -d --name $SERVICE_NAME -p 3000:3000 $CURRENT
  echo "Rolled back to $CURRENT"
fi
exit 1

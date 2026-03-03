#!/bin/bash

# Stock Agent AI - Application Initialization Script
# This script handles: cleanup, build, run, and devpod serve setup

set -e  # Exit on error

# Color codes for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration
CONTAINER_NAME="stock-app"
IMAGE_NAME="stock-app"
APP_PORT=8000
DEVPOD_PORT=8000

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}  Stock Agent AI - Initialization${NC}"
echo -e "${BLUE}========================================${NC}\n"

# Step 1: Check for existing container
echo -e "${YELLOW}[1/6] Checking for existing containers...${NC}"
if docker ps -a --format '{{.Names}}' | grep -q "^${CONTAINER_NAME}$"; then
    echo -e "${YELLOW}  → Found existing container '${CONTAINER_NAME}'${NC}"

    # Stop if running
    if docker ps --format '{{.Names}}' | grep -q "^${CONTAINER_NAME}$"; then
        echo -e "${YELLOW}  → Stopping container...${NC}"
        docker stop ${CONTAINER_NAME}
    fi

    # Remove container
    echo -e "${YELLOW}  → Removing container...${NC}"
    docker rm ${CONTAINER_NAME}
    echo -e "${GREEN}  ✓ Container removed${NC}"
else
    echo -e "${GREEN}  ✓ No existing container found${NC}"
fi

# Step 2: Kill processes on port (for devpod serve)
echo -e "\n${YELLOW}[2/6] Checking for processes using port ${APP_PORT}...${NC}"
DEVPOD_PIDS=$(lsof -ti :${DEVPOD_PORT} 2>/dev/null | grep -v "^$" || true)
if [ -n "$DEVPOD_PIDS" ]; then
    echo -e "${YELLOW}  → Found processes using port ${DEVPOD_PORT}${NC}"
    # Check if it's devpod serve
    for PID in $DEVPOD_PIDS; do
        PROCESS_CMD=$(ps -p $PID -o comm= 2>/dev/null || echo "unknown")
        echo -e "${YELLOW}  → Killing process $PID ($PROCESS_CMD)${NC}"
        kill -9 $PID 2>/dev/null || true
    done
    echo -e "${GREEN}  ✓ Processes killed${NC}"
else
    echo -e "${GREEN}  ✓ No processes found on port ${DEVPOD_PORT}${NC}"
fi

# Step 3: Check for other containers using the port
echo -e "\n${YELLOW}[3/6] Checking for other containers on port ${APP_PORT}...${NC}"
OTHER_CONTAINERS=$(docker ps --filter "publish=${APP_PORT}" --format "{{.Names}}" | grep -v "^${CONTAINER_NAME}$" || true)
if [ -n "$OTHER_CONTAINERS" ]; then
    echo -e "${YELLOW}  → Found containers using port ${APP_PORT}: ${OTHER_CONTAINERS}${NC}"
    for CONTAINER in $OTHER_CONTAINERS; do
        echo -e "${YELLOW}  → Stopping $CONTAINER...${NC}"
        docker stop $CONTAINER
    done
    echo -e "${GREEN}  ✓ Containers stopped${NC}"
else
    echo -e "${GREEN}  ✓ No other containers using port ${APP_PORT}${NC}"
fi

# Step 4: Build Docker image
echo -e "\n${YELLOW}[4/6] Building Docker image...${NC}"
docker build -t ${IMAGE_NAME} . || {
    echo -e "${RED}  ✗ Docker build failed${NC}"
    exit 1
}
echo -e "${GREEN}  ✓ Docker image built successfully${NC}"

# Step 5: Run container with corporate credentials
echo -e "\n${YELLOW}[5/6] Starting container...${NC}"

# Check if corporate credentials are available
if [ -n "$ANTHROPIC_AUTH_TOKEN" ]; then
    echo -e "${BLUE}  → Using corporate credentials (ANTHROPIC_AUTH_TOKEN)${NC}"
    docker run -d -p ${APP_PORT}:8000 \
      -e ANTHROPIC_AUTH_TOKEN="${ANTHROPIC_AUTH_TOKEN}" \
      -e ANTHROPIC_BASE_URL="${ANTHROPIC_BASE_URL}" \
      -e ANTHROPIC_MODEL="${ANTHROPIC_MODEL:-claude-sonnet-4-5}" \
      --name ${CONTAINER_NAME} ${IMAGE_NAME} || {
        echo -e "${RED}  ✗ Failed to start container${NC}"
        exit 1
    }
elif [ -n "$ANTHROPIC_API_KEY" ]; then
    echo -e "${BLUE}  → Using personal API key (ANTHROPIC_API_KEY)${NC}"
    docker run -d -p ${APP_PORT}:8000 \
      -e ANTHROPIC_API_KEY="${ANTHROPIC_API_KEY}" \
      --name ${CONTAINER_NAME} ${IMAGE_NAME} || {
        echo -e "${RED}  ✗ Failed to start container${NC}"
        exit 1
    }
else
    echo -e "${RED}  ✗ No ANTHROPIC credentials found!${NC}"
    echo -e "${RED}    Set ANTHROPIC_API_KEY or ANTHROPIC_AUTH_TOKEN${NC}"
    exit 1
fi

echo -e "${GREEN}  ✓ Container started successfully${NC}"

# Wait for container to be healthy
echo -e "${YELLOW}  → Waiting for app to be ready...${NC}"
sleep 3

# Check if container is running
if docker ps --format '{{.Names}}' | grep -q "^${CONTAINER_NAME}$"; then
    echo -e "${GREEN}  ✓ Container is running${NC}"
else
    echo -e "${RED}  ✗ Container failed to start${NC}"
    echo -e "${YELLOW}  → Container logs:${NC}"
    docker logs ${CONTAINER_NAME}
    exit 1
fi

# Step 6: Start devpod serve
echo -e "\n${YELLOW}[6/6] Starting devpod serve...${NC}"

# Kill any existing devpod serve processes and free up ports
echo -e "${YELLOW}  → Killing existing devpod processes...${NC}"
pkill -9 -f "devpod serve" 2>/dev/null || true

# Wait for ports to be released
sleep 2

# Check for processes on devpod ports (11001-11005)
for PORT in {11001..11005}; do
    PIDS=$(lsof -ti :$PORT 2>/dev/null || true)
    if [ -n "$PIDS" ]; then
        echo -e "${YELLOW}  → Killing processes on port $PORT...${NC}"
        echo "$PIDS" | xargs kill -9 2>/dev/null || true
    fi
done

# Wait for cleanup
sleep 1

# Start devpod serve in background
echo -e "${YELLOW}  → Starting devpod serve...${NC}"
nohup devpod serve :${DEVPOD_PORT} > /tmp/devpod-serve.log 2>&1 &
DEVPOD_PID=$!

# Wait for devpod to start
sleep 3

# Check if devpod serve is running
if ps -p $DEVPOD_PID > /dev/null 2>&1; then
    echo -e "${GREEN}  ✓ devpod serve started (PID: $DEVPOD_PID)${NC}"

    # Extract the URL from logs
    sleep 1
    DEVPOD_URL=$(cat /tmp/devpod-serve.log 2>/dev/null | grep -o 'https://devpod[^ ]*' | head -1)

    if [ -n "$DEVPOD_URL" ]; then
        echo -e "${GREEN}  ✓ devpod URL: ${DEVPOD_URL}${NC}"
    else
        echo -e "${YELLOW}  → devpod serve output:${NC}"
        cat /tmp/devpod-serve.log 2>/dev/null || echo "No output yet"
    fi
else
    echo -e "${YELLOW}  ⚠ devpod serve failed to start${NC}"
    if [ -f /tmp/devpod-serve.log ]; then
        echo -e "${YELLOW}  → Log output:${NC}"
        cat /tmp/devpod-serve.log
    fi
    echo -e "${YELLOW}  → You can manually start it later with: devpod serve :${DEVPOD_PORT}${NC}"
fi

# Final summary
echo -e "\n${BLUE}========================================${NC}"
echo -e "${GREEN}  ✓ Initialization Complete!${NC}"
echo -e "${BLUE}========================================${NC}\n"

echo -e "${GREEN}Access URLs:${NC}"
echo -e "  ${BLUE}Local:${NC}      http://localhost:${APP_PORT}"
echo -e "  ${BLUE}API Docs:${NC}   http://localhost:${APP_PORT}/docs"
if [ -n "$DEVPOD_URL" ]; then
    echo -e "  ${BLUE}Public:${NC}     ${DEVPOD_URL}"
fi

echo -e "\n${GREEN}Container Status:${NC}"
docker ps --filter "name=${CONTAINER_NAME}" --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"

echo -e "\n${GREEN}Useful Commands:${NC}"
echo -e "  ${YELLOW}View logs:${NC}       docker logs -f ${CONTAINER_NAME}"
echo -e "  ${YELLOW}Stop app:${NC}        docker stop ${CONTAINER_NAME}"
echo -e "  ${YELLOW}Restart app:${NC}     docker restart ${CONTAINER_NAME}"
echo -e "  ${YELLOW}devpod logs:${NC}     tail -f /tmp/devpod-serve.log"
echo -e "  ${YELLOW}Kill devpod:${NC}     pkill -f 'devpod serve'"

echo -e "\n${GREEN}Test the app:${NC}"
echo -e "  ${YELLOW}curl http://localhost:${APP_PORT}/api/company/Apple${NC}\n"

#!/bin/bash

# Quick Start Script for Docker Deployment
# Automates the deployment process

set -e

echo "========================================="
echo "Nocturne Quick Start"
echo "========================================="
echo ""

# Check if .env exists
if [ ! -f .env ]; then
    echo "Creating .env from .env.example..."
    cp .env.example .env
    echo "✓ .env file created"
    echo ""
    echo "⚠️  Please edit .env and configure your API keys:"
    echo "   - TAAPI_API_KEY"
    echo "   - HYPERLIQUID_PRIVATE_KEY"
    echo "   - OPENROUTER_API_KEY"
    echo "   - ASSETS (e.g., 'BTC ETH SOL')"
    echo "   - INTERVAL (e.g., '5m', '1h')"
    echo "   - LLM_MODEL (e.g., 'x-ai/grok-4')"
    echo ""
    echo "After configuring .env, run this script again."
    exit 0
fi

# Verify configuration
echo "Verifying configuration..."
if [ -f scripts/verify-deployment.sh ]; then
    bash scripts/verify-deployment.sh
    if [ $? -ne 0 ]; then
        echo ""
        echo "✗ Verification failed. Please fix the issues and try again."
        exit 1
    fi
fi

echo ""
echo "Starting deployment..."
echo ""

# Check if docker-compose is available
if command -v docker-compose &> /dev/null || docker compose version &> /dev/null; then
    echo "Using docker-compose..."

    # Stop existing container if running
    docker-compose down 2>/dev/null || docker compose down 2>/dev/null || true

    # Build and start
    if docker compose version &> /dev/null; then
        docker compose up -d --build
    else
        docker-compose up -d --build
    fi

    echo ""
    echo "✓ Container started successfully!"
    echo ""
    echo "View logs:"
    echo "  docker-compose logs -f"
    echo "  or: docker compose logs -f"
    echo ""
else
    echo "Using docker directly..."

    # Stop existing container if running
    docker stop nocturne-agent 2>/dev/null || true
    docker rm nocturne-agent 2>/dev/null || true

    # Build
    echo "Building image..."
    docker build --platform linux/amd64 -t nocturne-trading-agent .

    # Run
    echo "Starting container..."
    docker run -d \
        --name nocturne-agent \
        -p 3000:3000 \
        --env-file .env \
        --restart unless-stopped \
        nocturne-trading-agent

    echo ""
    echo "✓ Container started successfully!"
    echo ""
    echo "View logs:"
    echo "  docker logs -f nocturne-agent"
    echo ""
fi

# Wait a bit for startup
echo "Waiting for agent to start..."
sleep 5

# Try to fetch diary endpoint
echo "Testing API endpoint..."
if curl -s http://localhost:3000/diary?limit=1 > /dev/null; then
    echo "✓ API is responding"
else
    echo "⚠️  API not responding yet (this is normal, it may need more time to start)"
fi

echo ""
echo "========================================="
echo "Deployment Complete!"
echo "========================================="
echo ""
echo "API Endpoints:"
echo "  http://localhost:3000/diary"
echo "  http://localhost:3000/logs?path=llm_requests.log"
echo ""
echo "Monitor your trades:"
echo "  Check your wallet on https://hypurrscan.io/"
echo ""

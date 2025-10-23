#!/bin/bash

# Deployment Verification Script
# Checks that all prerequisites are met before deployment

set -e

echo "========================================="
echo "Nocturne Deployment Verification"
echo "========================================="
echo ""

ERRORS=0

# Function to print status
print_status() {
    if [ $1 -eq 0 ]; then
        echo "✓ $2"
    else
        echo "✗ $2"
        ((ERRORS++))
    fi
}

# Check for .env file
echo "Checking configuration..."
if [ -f .env ]; then
    print_status 0 ".env file exists"

    # Check required variables
    required_vars=("TAAPI_API_KEY" "HYPERLIQUID_PRIVATE_KEY" "OPENROUTER_API_KEY" "ASSETS" "INTERVAL" "LLM_MODEL")

    for var in "${required_vars[@]}"; do
        if grep -q "^${var}=" .env && ! grep -q "^${var}=.*_here" .env && ! grep -q "^${var}=$" .env; then
            print_status 0 "$var is configured"
        else
            print_status 1 "$var is missing or not configured"
        fi
    done
else
    print_status 1 ".env file not found"
    echo "  Run: cp .env.example .env"
fi

echo ""

# Check Docker
echo "Checking Docker..."
if command -v docker &> /dev/null; then
    print_status 0 "Docker is installed"

    if docker ps &> /dev/null; then
        print_status 0 "Docker daemon is running"
    else
        print_status 1 "Docker daemon is not running"
    fi
else
    print_status 1 "Docker is not installed"
fi

echo ""

# Check EigenX CLI (optional)
echo "Checking EigenX CLI (optional for EigenCloud deployment)..."
if command -v eigenx &> /dev/null; then
    print_status 0 "EigenX CLI is installed"
    EIGENX_VERSION=$(eigenx --version 2>&1 || echo "unknown")
    echo "  Version: $EIGENX_VERSION"
else
    echo "  EigenX CLI not found (only needed for EigenCloud deployment)"
fi

echo ""

# Check project files
echo "Checking project files..."
files=("Dockerfile" "pyproject.toml" "poetry.lock" "src/main.py")
for file in "${files[@]}"; do
    if [ -f "$file" ]; then
        print_status 0 "$file exists"
    else
        print_status 1 "$file not found"
    fi
done

echo ""
echo "========================================="

if [ $ERRORS -eq 0 ]; then
    echo "✓ All checks passed! Ready to deploy."
    echo ""
    echo "Next steps:"
    echo "  Docker: docker-compose up -d"
    echo "  or: docker build -t nocturne-trading-agent . && docker run -d -p 3000:3000 --env-file .env nocturne-trading-agent"
    echo "  EigenCloud: eigenx app deploy"
    exit 0
else
    echo "✗ $ERRORS check(s) failed. Please fix the issues above."
    echo ""
    echo "See DEPLOYMENT.md for detailed instructions."
    exit 1
fi

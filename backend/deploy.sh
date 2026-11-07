#!/usr/bin/env bash
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

echo "=========================================="
echo " Deploying Codo Microservices Stack       "
echo "=========================================="

# 1. Check for .env file
if [ ! -f ".env" ]; then
    if [ -f "deploy.env" ]; then
        cp deploy.env .env
        echo "--> Copied deploy.env to .env"
    else
        echo "Error: Missing .env file in backend/ directory!"
        echo "Please create .env by running:"
        echo "  cp deploy.env.example .env"
        echo "and fill in your database, domain, and API keys."
        exit 1
    fi
fi

# 2. Check for Firebase serviceAccountkey.json
if [ ! -f "services/auth/serviceAccountkey.json" ]; then
    echo "Warning: services/auth/serviceAccountkey.json not found!"
    echo "The Auth service requires this file to verify Firebase ID tokens."
    echo "Please copy your serviceAccountkey.json into services/auth/ before proceeding."
    read -p "Continue anyway? (y/N): " -n 1 -r
    echo ""
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        exit 1
    fi
fi

# 3. Pull / Build and Start Containers
echo "--> Building and starting containers with Docker Compose..."
docker compose -f docker-compose.prod.yml --env-file .env up -d --build --remove-orphans

echo ""
echo "--> Stack status:"
docker compose -f docker-compose.prod.yml ps

echo ""
echo "=========================================================="
echo " Deployment successful!"
echo " Monitor live logs anytime with:"
echo "   docker compose -f docker-compose.prod.yml logs -f gateway"
echo "   docker compose -f docker-compose.prod.yml logs -f caddy"
echo "=========================================================="


#!/bin/bash

echo "=========================================="
echo "E-Commerce Data Pipeline - Quick Start"
echo "=========================================="

# Check Docker
if ! command -v docker &> /dev/null; then
    echo "ERROR: Docker not found. Please install Docker Desktop first."
    echo "Download from: https://www.docker.com/products/docker-desktop/"
    exit 1
fi

# Create directories
echo "Creating directories..."
mkdir -p airflow/logs airflow/plugins data/generated

# Copy env file
if [ ! -f .env ]; then
    echo "Creating .env file..."
    cp .env.example .env
fi

# Start Docker Compose
echo "Starting Docker containers..."
docker-compose up -d

echo ""
echo "Waiting for services to start (60 seconds)..."
sleep 60

echo ""
echo "=========================================="
echo "Services Started!"
echo "=========================================="
echo ""
echo "Airflow Web UI: http://localhost:8080"
echo "  Username: admin"
echo "  Password: admin"
echo ""
echo "PostgreSQL:"
echo "  Host: localhost"
echo "  Port: 5432"
echo "  Database: ecommerce"
echo "  User: ecommerce_user"
echo "  Password: change_me_secure_password"
echo ""
echo "Next Steps:"
echo "1. Open http://localhost:8080 in browser"
echo "2. Login with admin/admin"
echo "3. Find 'ecommerce_etl_pipeline' DAG"
echo "4. Toggle it ON and trigger manually"
echo "5. Wait 5-10 minutes for completion"
echo ""
echo "To check status:"
echo "  docker-compose ps"
echo ""
echo "To view logs:"
echo "  docker-compose logs -f"
echo ""
echo "To stop:"
echo "  docker-compose down"
echo ""

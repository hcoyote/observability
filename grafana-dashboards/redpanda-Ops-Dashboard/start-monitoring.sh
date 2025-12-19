#!/bin/bash
set -e

echo "========================================"
echo "Redpanda Ops Dashboard - Test Environment"
echo "========================================"
echo ""

# Check if .env file exists
if [ ! -f .env ]; then
    echo "📋 No .env file found. Let me help you create one..."
    echo ""

    # Check if environment variables are already set
    if [ -n "$REDPANDA_CLOUD_PROM_URL" ] && [ -n "$REDPANDA_CLOUD_PROM_USER" ] && [ -n "$REDPANDA_CLOUD_PROM_PASS" ]; then
        echo "✓ Found environment variables already set"
        echo ""
        echo "Using:"
        echo "  URL: $REDPANDA_CLOUD_PROM_URL"
        echo "  User: $REDPANDA_CLOUD_PROM_USER"
        echo ""

        read -p "Do you want to save these to .env file? (y/n) " -n 1 -r
        echo ""
        if [[ $REPLY =~ ^[Yy]$ ]]; then
            cat > .env <<EOF
REDPANDA_CLOUD_PROM_URL=$REDPANDA_CLOUD_PROM_URL
REDPANDA_CLOUD_PROM_USER=$REDPANDA_CLOUD_PROM_USER
REDPANDA_CLOUD_PROM_PASS=$REDPANDA_CLOUD_PROM_PASS
GRAFANA_ADMIN_USER=admin
GRAFANA_ADMIN_PASSWORD=admin
EOF
            echo "✓ Saved to .env file"
        fi
    else
        echo "Please provide your Redpanda Cloud credentials:"
        echo ""

        read -p "Prometheus URL (e.g., https://cluster.example.com/public_metrics): " prom_url
        read -p "Username: " prom_user
        read -sp "Password: " prom_pass
        echo ""
        echo ""

        # Create .env file
        cat > .env <<EOF
REDPANDA_CLOUD_PROM_URL=$prom_url
REDPANDA_CLOUD_PROM_USER=$prom_user
REDPANDA_CLOUD_PROM_PASS=$prom_pass
GRAFANA_ADMIN_USER=admin
GRAFANA_ADMIN_PASSWORD=admin
EOF
        echo "✓ Created .env file"

        # Load the .env file
        export $(cat .env | grep -v '^#' | xargs)
    fi
else
    echo "✓ Found .env file"
    # Load environment variables
    export $(cat .env | grep -v '^#' | xargs)
fi

echo ""
echo "========================================"
echo "Building dashboard..."
echo "========================================"
echo ""

# Build the dashboard if output doesn't exist
if [ ! -f output/redpanda-ops-dashboard.json ]; then
    echo "Building dashboard JSON..."
    make build
else
    echo "✓ Dashboard already built"
fi

# Copy dashboard to Grafana directory
echo "Copying dashboard to Grafana..."
cp output/redpanda-ops-dashboard.json grafana/dashboards/

echo ""
echo "========================================"
echo "Starting services..."
echo "========================================"
echo ""

# Start docker compose
docker-compose up -d

echo ""
echo "========================================"
echo "✓ Services started successfully!"
echo "========================================"
echo ""
echo "Access your monitoring stack:"
echo "  📊 Grafana:    http://localhost:3000"
echo "      Username:  admin"
echo "      Password:  admin"
echo ""
echo "  📈 Prometheus: http://localhost:9090"
echo ""
echo "To view logs:"
echo "  docker-compose logs -f"
echo ""
echo "To stop services:"
echo "  docker-compose down"
echo ""

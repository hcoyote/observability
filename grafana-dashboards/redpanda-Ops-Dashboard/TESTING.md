# Testing Guide - Redpanda Ops Dashboard

Quick reference for testing the dashboard with a local Prometheus + Grafana stack.

## Quick Start (5 minutes)

```bash
# 1. Run the interactive setup
./start-monitoring.sh

# This will:
#  - Prompt for your Redpanda Cloud credentials
#  - Create a .env file
#  - Build the dashboard
#  - Start Prometheus + Grafana
#  - Open the dashboard in your browser
```

**Access the services:**
- Grafana: http://localhost:3000 (admin/admin)
- Prometheus: http://localhost:9090

## Manual Setup

If you prefer manual setup:

```bash
# 1. Create .env file
cp .env.example .env

# 2. Edit .env with your credentials
# REDPANDA_CLOUD_PROM_URL=https://your-cluster.cloud.redpanda.com/public_metrics
# REDPANDA_CLOUD_PROM_USER=your-username
# REDPANDA_CLOUD_PROM_PASS=your-password

# 3. Start the test environment
make test-env-up
```

## Getting Redpanda Cloud Credentials

1. Log into Redpanda Cloud Console
2. Navigate to your cluster
3. Go to "Monitoring" or "Metrics" section
4. Look for "Prometheus" or "External Metrics" credentials
5. Copy the URL, username, and password

## Common Commands

```bash
make test-env-setup    # Interactive setup and start
make test-env-up       # Start services
make test-env-down     # Stop services
make test-env-restart  # Restart services
make test-env-logs     # View logs (Ctrl+C to exit)
make test-env-status   # Show service status
make test-env-clean    # Stop and remove all data
```

## Verifying the Setup

### Check Prometheus is Scraping

1. Open http://localhost:9090/targets
2. Look for `redpanda-cloud` job
3. Status should show "UP" in green
4. If down, check:
   - Credentials in `.env` file
   - URL format (should include `https://` and `/public_metrics`)
   - Network connectivity

### Check Grafana Dashboard

1. Open http://localhost:3000
2. Login with admin/admin
3. Go to "Dashboards" → "Redpanda" folder
4. Open "Redpanda Ops Dashboard"
5. You should see metrics flowing

### Query Prometheus Directly

1. Open http://localhost:9090
2. Try a simple query: `redpanda_application_uptime_seconds_total`
3. Click "Execute"
4. If you see data, Prometheus is working correctly

## Troubleshooting

### Services won't start

```bash
# Check if ports are already in use
lsof -i :3000  # Grafana
lsof -i :9090  # Prometheus

# View detailed logs
make test-env-logs

# Clean and restart
make test-env-clean
make test-env-up
```

### Prometheus shows "DOWN" for redpanda-cloud

**Check credentials:**
```bash
cat .env
# Verify URL, username, and password are correct
```

**Test credentials manually:**
```bash
curl -u "$REDPANDA_CLOUD_PROM_USER:$REDPANDA_CLOUD_PROM_PASS" \
  "$REDPANDA_CLOUD_PROM_URL"
# Should return Prometheus metrics
```

**View Prometheus logs:**
```bash
docker-compose logs prometheus
# Look for authentication errors or connection issues
```

### Dashboard shows "No data"

1. Check Prometheus is scraping (http://localhost:9090/targets)
2. Verify time range in Grafana (default: last 15 minutes)
3. Check if your cluster has recent activity
4. Try querying Prometheus directly to verify data exists

### Grafana won't load dashboard

```bash
# Check if dashboard was copied
ls -la grafana/dashboards/

# Rebuild and restart
make build
cp output/redpanda-ops-dashboard.json grafana/dashboards/
make test-env-restart
```

## Environment Variables

Required for test environment:

```bash
REDPANDA_CLOUD_PROM_URL   # Full URL with /public_metrics path
REDPANDA_CLOUD_PROM_USER  # Prometheus scrape username
REDPANDA_CLOUD_PROM_PASS  # Prometheus scrape password
```

Optional:

```bash
GRAFANA_ADMIN_USER=admin      # Grafana login username
GRAFANA_ADMIN_PASSWORD=admin  # Grafana login password
```

## Data Persistence

- Prometheus data: Stored in Docker volume `prometheus_data`
- Grafana data: Stored in Docker volume `grafana_data`
- To wipe all data: `make test-env-clean`

## Architecture

```
┌─────────────┐
│ Redpanda    │
│ Cloud       │
│ /public_    │
│  metrics    │
└──────┬──────┘
       │ HTTPS + Basic Auth
       │ (scrape every 30s)
       ▼
┌─────────────┐      ┌─────────────┐
│ Prometheus  │◄─────┤ Grafana     │
│ :9090       │      │ :3000       │
│             │      │             │
│ Stores      │      │ Displays    │
│ metrics     │      │ dashboard   │
└─────────────┘      └─────────────┘
```

## Next Steps

Once you verify the dashboard works locally:

1. Customize panels in `dashboard.jsonnet`
2. Rebuild: `make build`
3. Restart Grafana: `make test-env-restart`
4. Deploy to production Grafana using Grizzly (see README.md)

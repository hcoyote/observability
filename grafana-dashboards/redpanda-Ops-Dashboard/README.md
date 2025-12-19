# Redpanda Ops Dashboard - Grafonnet

This directory contains the Redpanda Ops Dashboard converted to Grafonnet (Jsonnet) format for observability-as-code.

## Structure

**Core Files:**
- `dashboard.jsonnet` - Main dashboard definition
- `helpers.libsonnet` - Reusable helper functions for common panel types
- `grr.jsonnet` - Grizzly resource definitions
- `.grizzly.yaml` - Grizzly configuration
- `jsonnetfile.json` - Jsonnet dependencies (grafonnet-lib)

**Build System:**
- `Dockerfile` - Docker container with all build tools
- `Makefile` - Build automation and commands
- `output/` - Generated dashboard JSON files (created by build)

**Test Environment:**
- `docker-compose.yml` - Local Prometheus + Grafana stack
- `start-monitoring.sh` - Interactive setup script
- `prometheus/` - Prometheus configuration
- `grafana/` - Grafana provisioning and dashboards
- `.env.example` - Template for Redpanda Cloud credentials

## Dashboard Overview

**Redpanda Ops Dashboard**
- **UID**: `FejE4c6nz`
- **Panels**: 41 total
  - 19 timeseries panels
  - 10 stat panels
  - 5 text panels
  - 4 gauge panels
  - 2 table panels
- **Variables**:
  - `DS_PROMETHEUS` - Prometheus datasource
  - `node` - Instance filter
  - `exported_node` - Exported instance filter
  - `node_shard` - Shard filter
  - `aggr_criteria` - Aggregation criteria
  - `data_cluster` - Data cluster filter
  - `Filters` - Ad-hoc filters

## Quick Start

### Option 1: Test with Local Prometheus + Grafana (Recommended)

The fastest way to see your dashboard in action with real Redpanda Cloud data:

```bash
# Interactive setup (prompts for credentials)
./start-monitoring.sh

# Or use environment variables
export REDPANDA_CLOUD_PROM_URL="https://your-cluster.cloud.redpanda.com/public_metrics"
export REDPANDA_CLOUD_PROM_USER="your-username"
export REDPANDA_CLOUD_PROM_PASS="your-password"
make test-env-up
```

This starts:
- **Grafana** on http://localhost:3000 (admin/admin) with dashboard pre-loaded
- **Prometheus** on http://localhost:9090 scraping your Redpanda Cloud cluster

To stop: `make test-env-down`

### Option 2: Build Dashboard Only

If you just want to build the dashboard JSON:

```bash
# Build the Docker image
make docker-build

# Build the dashboard JSON
make docker-build-dashboard

# Output will be in ./output/redpanda-ops-dashboard.json
```

## Prerequisites (Local Installation)

If you prefer to run locally without Docker, install the required tools:

```bash
# Install jsonnet
brew install jsonnet

# Install jsonnet-bundler (jb) for dependency management
go install github.com/jsonnet-bundler/jsonnet-bundler/cmd/jb@latest

# Install Grizzly
go install github.com/grafana/grizzly/cmd/grr@latest
```

## Setup

1. Install Grafonnet dependencies:

```bash
cd redpanda-ops-dashboard
jb install
```

This will create a `vendor/` directory with the grafonnet library.

2. Configure Grafana connection:

```bash
export GRAFANA_URL="https://your-grafana-instance.com"
export GRAFANA_TOKEN="your-api-token"
```

Or edit `.grizzly.yaml` directly with your Grafana URL and token.

## Makefile Targets

The included Makefile provides convenient targets for all operations:

```bash
# Show all available targets
make help

# Install dependencies
make install

# Build dashboard JSON to output/
make build

# Preview the generated JSON
make preview

# Show dashboard statistics
make stats

# Validate jsonnet and JSON output
make validate

# Clean output files only
make clean-output

# Clean vendor dependencies only
make clean-vendor

# Clean everything
make clean-all

# Apply to Grafana (requires GRAFANA_URL and GRAFANA_TOKEN)
make apply

# Show diff with Grafana
make diff

# Watch for changes and auto-apply
make watch
```

### Docker-specific targets

```bash
# Build Docker image
make docker-build

# Build dashboard using Docker
make docker-build-dashboard

# Open interactive shell in container
make docker-shell
```

## Usage

### Using Make (Recommended)

```bash
# Build the dashboard
make build

# Validate the output
make validate

# View statistics
make stats
```

### Manual Commands

#### Preview the dashboard JSON

Generate the dashboard JSON without applying:

```bash
grr show grr.jsonnet
```

Or use jsonnet directly:

```bash
jsonnet -J vendor dashboard.jsonnet
```

### View differences

See what changes would be made to Grafana:

```bash
grr diff grr.jsonnet
```

### Apply to Grafana

Deploy the dashboard to Grafana:

```bash
grr apply grr.jsonnet
```

### Watch for changes

Automatically apply changes when files are modified:

```bash
grr watch grr.jsonnet
```

### Pull from Grafana

Pull the current dashboard from Grafana:

```bash
grr pull Dashboard.redpanda-ops
```

## Development

### Helper Functions

The `helpers.libsonnet` file provides reusable functions for creating panels:

- `statPanel()` - Create stat panels with consistent styling
- `gaugePanel()` - Create gauge panels with thresholds
- `timeseriesPanel()` - Create timeseries graphs
- `tablePanel()` - Create table panels

### Adding New Panels

Example of adding a new stat panel:

```jsonnet
helpers.statPanel(
  title='My Metric',
  expr='my_prometheus_query{}',
  gridPos={ h: 4, w: 4, x: 0, y: 0 },
  unit='short',
)
```

### Modifying Variables

Template variables are defined in the main `dashboard.jsonnet` file using `.addTemplate()` calls.

## Benefits of Grafonnet

1. **DRY Code**: Reuse panel definitions with helper functions
2. **Version Control**: Track changes in Git with meaningful diffs
3. **Templating**: Generate multiple similar panels programmatically
4. **Type Safety**: Catch errors before deployment
5. **Code Review**: Review dashboard changes like code
6. **CI/CD Integration**: Automate dashboard deployments

## Notes

- The dashboard maintains the same UID (`FejE4c6nz`) as the original
- Template variables use `[[variable]]` syntax for compatibility
- Some complex panels may require additional customization
- The dashboard is set to auto-refresh every 5 seconds
- Time range defaults to last 15 minutes

## Testing with Local Environment

### Setup

1. Get your Redpanda Cloud metrics credentials from the Redpanda Cloud console
2. Run the interactive setup:

```bash
./start-monitoring.sh
```

Or create a `.env` file from the template:

```bash
cp .env.example .env
# Edit .env with your credentials
```

### Available Commands

```bash
make test-env-setup    # Interactive setup and start
make test-env-up       # Start Prometheus + Grafana
make test-env-down     # Stop services
make test-env-restart  # Restart services
make test-env-logs     # View logs
make test-env-status   # Show service status
make test-env-clean    # Stop and remove all data
```

### Accessing Services

Once started:
- **Grafana**: http://localhost:3000
  - Username: `admin`
  - Password: `admin`
  - Dashboard: Pre-loaded in "Redpanda" folder
- **Prometheus**: http://localhost:9090
  - Targets: Check at http://localhost:9090/targets
  - Query interface available

## Deploying to Production Grafana

To apply dashboards to your production Grafana, set environment variables:

```bash
export GRAFANA_URL="https://your-grafana-instance.com"
export GRAFANA_TOKEN="your-api-token"

# Then use make targets
make diff    # Preview changes
make apply   # Apply to Grafana
make watch   # Watch and auto-apply changes
```

With Docker:

```bash
docker run --rm \
  -v $(pwd):/workspace \
  -v $(pwd)/output:/workspace/output \
  -e GRAFANA_URL="https://your-grafana.com" \
  -e GRAFANA_TOKEN="your-token" \
  redpanda-ops-dashboard:latest make apply
```

## Troubleshooting

**Missing vendor directory**:
```bash
make install
# or manually: jb install
```

**Grafana connection issues**:
Check your `GRAFANA_URL` and `GRAFANA_TOKEN` environment variables.

**Jsonnet errors**:
Validate syntax with:
```bash
make validate
# or manually: jsonnet -J vendor dashboard.jsonnet | jq .
```

**Docker issues**:
```bash
# Rebuild the image
make docker-build

# Check if tools are available
make docker-shell
# Inside container: which jb jsonnet grr
```

**Output directory permissions**:
The output directory is mounted as a volume. Ensure it's writable:
```bash
mkdir -p output
chmod 755 output
```

**Test environment issues**:
```bash
# Check if services are running
make test-env-status

# View logs for debugging
make test-env-logs

# Restart services
make test-env-restart

# Clean and restart from scratch
make test-env-clean
make test-env-up
```

**Prometheus not scraping**:
- Check credentials in `.env` file
- Verify URL format: `https://your-cluster.cloud.redpanda.com/public_metrics`
- Check Prometheus targets: http://localhost:9090/targets
- View Prometheus logs: `docker-compose logs prometheus`

## Further Reading

- [Grafonnet Documentation](https://github.com/grafana/grafonnet-lib)
- [Grizzly Documentation](https://grafana.github.io/grizzly/)
- [Jsonnet Tutorial](https://jsonnet.org/learning/tutorial.html)

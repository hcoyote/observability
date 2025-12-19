local grafana = import 'grafonnet/grafana.libsonnet';
local dashboard = grafana.dashboard;
local prometheus = grafana.prometheus;
local template = grafana.template;
local row = grafana.row;
local graphPanel = grafana.graphPanel;
local statPanel = grafana.statPanel;
local gaugePanel = grafana.gaugePanel;
local tablePanel = grafana.tablePanel;
local textPanel = grafana.text;

// Import helper functions
local helpers = import 'helpers.libsonnet';

dashboard.new(
  'Redpanda Ops Dashboard',
  uid='FejE4c6nz',
  editable=true,
  time_from='now-15m',
  time_to='now',
  refresh='5s',
  graphTooltip='shared_crosshair',
)
.addTemplate(
  template.datasource(
    'DS_PROMETHEUS',
    'prometheus',
    'Prometheus',
    hide='',
  )
)
.addTemplate(
  template.new(
    'node',
    '$DS_PROMETHEUS',
    'label_values(instance)',
    refresh='load',
    multi=true,
    includeAll=true,
  )
)
.addTemplate(
  template.new(
    'exported_node',
    '$DS_PROMETHEUS',
    'label_values(exported_instance)',
    refresh='load',
    multi=true,
    includeAll=true,
  )
)
.addTemplate(
  template.new(
    'node_shard',
    '$DS_PROMETHEUS',
    'label_values(shard)',
    refresh='load',
    multi=true,
    includeAll=true,
  )
)
.addTemplate(
  template.custom(
    'aggr_criteria',
    'cluster,pod,instance,shard,instance\\,shard,pod\\,shard',
    'cluster',
  )
)
.addTemplate(
  template.new(
    'data_cluster',
    '$DS_PROMETHEUS',
    'label_values(redpanda_cloud_data_cluster_name)',
    refresh='load',
    multi=true,
    includeAll=true,
  )
)
.addTemplate(
  template.adhoc(
    name='Filters',
    datasource='$DS_PROMETHEUS',
  )
)
.addPanels([
  // Row header
  row.new(title='', collapse=false) { gridPos: { h: 1, w: 24, x: 0, y: 0 } },

  // Info text panel
  textPanel.new(
    title='',
    mode='markdown',
    content='',
  ) { gridPos: { h: 2, w: 24, x: 0, y: 1 } },

  // Top row stats - Nodes Up
  helpers.statPanel(
    title='Nodes Up',
    expr='count by (app) (redpanda_application_uptime_seconds_total{redpanda_cloud_data_cluster_name=~"[[data_cluster]]"}) OR on() vector(0)',
    gridPos={ h: 8, w: 4, x: 0, y: 3 },
    unit='none',
    colorMode='value',
    graphMode='area',
  ),

  // Node Uptime
  helpers.statPanel(
    title='Node Uptime',
    expr='min(redpanda_application_uptime_seconds_total{instance=~"[[node]]",exported_instance=~"[[exported_node]]",redpanda_cloud_data_cluster_name=~"[[data_cluster]]"})',
    gridPos={ h: 8, w: 4, x: 4, y: 3 },
    unit='s',
    colorMode='value',
    graphMode='area',
  ),

  // Topics
  helpers.statPanel(
    title='Topics',
    expr='count(count by (redpanda_topic) (redpanda_kafka_max_offset{instance=~"[[node]]",exported_instance=~"[[exported_node]]",redpanda_cloud_data_cluster_name=~"[[data_cluster]]"}))',
    gridPos={ h: 4, w: 4, x: 8, y: 3 },
    unit='none',
  ),

  // Throughput
  helpers.statPanel(
    title='Throughput',
    expr='sum(rate(redpanda_kafka_request_bytes_total{instance=~"[[node]]",exported_instance=~"[[exported_node]]",shard=~"[[node_shard]]",redpanda_cloud_data_cluster_name=~"[[data_cluster]]"}[1m]))',
    gridPos={ h: 8, w: 4, x: 12, y: 3 },
    unit='Bps',
    colorMode='value',
    graphMode='area',
  ),

  // Leadership Transfers
  helpers.statPanel(
    title='Leadership Transfers / 5min',
    expr='sum(increase(redpanda_raft_leadership_changes{instance=~"[[node]]",exported_instance=~"[[exported_node]]",shard=~"[[node_shard]]",redpanda_cloud_data_cluster_name=~"[[data_cluster]]"}[5m]))',
    gridPos={ h: 4, w: 4, x: 16, y: 3 },
    unit='none',
  ),

  // Under replicated partitions
  helpers.statPanel(
    title='Under replicated partitions by topic',
    expr='sum by (redpanda_topic) (redpanda_cluster_partition_under_replicated_replicas{instance=~"[[node]]",exported_instance=~"[[exported_node]]",shard=~"[[node_shard]]",redpanda_cloud_data_cluster_name=~"[[data_cluster]]"})',
    gridPos={ h: 4, w: 4, x: 20, y: 3 },
    unit='none',
    thresholds=[
      { color: 'green', value: null },
      { color: 'red', value: 1 },
    ],
  ),

  // Partitions
  helpers.statPanel(
    title='Partitions',
    expr='count(count by (redpanda_topic,redpanda_partition) (redpanda_kafka_max_offset{instance=~"[[node]]",exported_instance=~"[[exported_node]]",redpanda_cloud_data_cluster_name=~"[[data_cluster]]"}))',
    gridPos={ h: 4, w: 4, x: 8, y: 7 },
    unit='none',
  ),

  // Partition Offset Balance Deviation
  helpers.statPanel(
    title='Partition Offset Balance Deviation',
    expr='stddev(sum by (redpanda_topic,redpanda_partition) (redpanda_kafka_max_offset{instance=~"[[node]]",exported_instance=~"[[exported_node]]",redpanda_cloud_data_cluster_name=~"[[data_cluster]]\"})) / avg(sum by (redpanda_topic,redpanda_partition) (redpanda_kafka_max_offset{instance=~"[[node]]",exported_instance=~"[[exported_node]]",redpanda_cloud_data_cluster_name=~"[[data_cluster]]\"}))',
    gridPos={ h: 4, w: 4, x: 16, y: 7 },
    unit='percentunit',
  ),

  // Leaderless Partitions
  helpers.statPanel(
    title='Leaderless Partitions',
    expr='sum(redpanda_cluster_partition_leader_id{instance=~"[[node]]",exported_instance=~"[[exported_node]]",shard=~"[[node_shard]]",redpanda_cloud_data_cluster_name=~"[[data_cluster]]"} == -1)',
    gridPos={ h: 4, w: 4, x: 20, y: 7 },
    unit='none',
    thresholds=[
      { color: 'green', value: null },
      { color: 'red', value: 1 },
    ],
  ),

  // Storage Used (Gauge)
  helpers.gaugePanel(
    title='Storage Used',
    expr='(1 - (sum(redpanda_storage_disk_free_bytes{instance=~".*",shard=~".*",redpanda_cloud_data_cluster_name=~""}) / sum(redpanda_storage_disk_total_bytes{instance=~".*",shard=~".*",redpanda_cloud_data_cluster_name=~""}))) * 100',
    gridPos={ h: 5, w: 4, x: 0, y: 11 },
    unit='percent',
    min=0,
    max=100,
    thresholds=[
      { color: 'green', value: null },
      { color: '#EAB839', value: 75 },
      { color: 'red', value: 90 },
    ],
  ),

  // CPU Utilization (Gauge)
  helpers.gaugePanel(
    title='CPU Utilization',
    expr='avg(redpanda_cpu_busy_seconds_total{instance=~"[[node]]",exported_instance=~"[[exported_node]]",shard=~"[[node_shard]]",redpanda_cloud_data_cluster_name=~"[[data_cluster]]"})',
    gridPos={ h: 8, w: 4, x: 4, y: 11 },
    unit='percentunit',
    min=0,
    max=1,
    thresholds=[
      { color: 'green', value: null },
      { color: '#EAB839', value: 0.75 },
      { color: 'red', value: 0.9 },
    ],
  ),

  // Kafka RPC Active Connections (Timeseries)
  helpers.timeseriesPanel(
    title='Kafka RPC: Currently active connections',
    expr='sum(redpanda_rpc_active_connections{instance=~"[[node]]",exported_instance=~"[[exported_node]]",shard=~"[[node_shard]]",redpanda_cloud_data_cluster_name=~"[[data_cluster]]"}) by ([[aggr_criteria]])',
    gridPos={ h: 8, w: 4, x: 8, y: 11 },
    legendFormat='Pod: {{pod}}, Node: {{instance}}, Shard: {{shard}}',
    description='Shows the number of clients actively connected. A sudden, extreme change in this metric may indicate problems with connection.',
  ),

  // Storage Health
  helpers.statPanel(
    title='Storage Health',
    expr='min(redpanda_storage_disk_free_space_alert{instance=~"[[node]]",exported_instance=~"[[exported_node]]",redpanda_cloud_data_cluster_name=~"[[data_cluster]]"})',
    gridPos={ h: 3, w: 4, x: 0, y: 16 },
    unit='none',
    thresholds=[
      { color: 'green', value: null },
      { color: 'red', value: 1 },
    ],
  ),

  // Produce Latency (Timeseries)
  helpers.timeseriesPanel(
    title='Produce Latency',
    expr='histogram_quantile(0.99, sum by (le,instance,shard) (rate(redpanda_kafka_request_latency_seconds_bucket{instance=~"[[node]]",exported_instance=~"[[exported_node]]",shard=~"[[node_shard]]",redpanda_request=~"produce",redpanda_cloud_data_cluster_name=~"[[data_cluster]]"}[1m])))',
    gridPos={ h: 9, w: 8, x: 0, y: 19 },
    legendFormat='p99 - Pod: {{pod}}, Node: {{instance}}, Shard: {{shard}}',
    unit='s',
  ),

  // IO Queue Write Operations (Timeseries)
  helpers.timeseriesPanel(
    title='IO Queue Write Operations',
    expr='sum by ([[aggr_criteria]]) (rate(redpanda_io_queue_total_write_ops{instance=~"[[node]]",exported_instance=~"[[exported_node]]",shard=~"[[node_shard]]",redpanda_cloud_data_cluster_name=~"[[data_cluster]]"}[1m]))',
    gridPos={ h: 9, w: 8, x: 8, y: 19 },
    legendFormat='Pod: {{pod}}, Node: {{instance}}, Shard: {{shard}}',
    unit='ops',
  ),

  // Bytes Received via Kafka RPC (Timeseries)
  helpers.timeseriesPanel(
    title='Bytes Received via Kafka RPC',
    expr='sum by ([[aggr_criteria]]) (rate(redpanda_rpc_received_bytes{instance=~"[[node]]",exported_instance=~"[[exported_node]]",shard=~"[[node_shard]]",redpanda_server=~"kafka",redpanda_cloud_data_cluster_name=~"[[data_cluster]]"}[1m]))',
    gridPos={ h: 9, w: 8, x: 16, y: 19 },
    legendFormat='Pod: {{pod}}, Node: {{instance}}, Shard: {{shard}}',
    unit='Bps',
  ),

  // Fetch Latency (Timeseries)
  helpers.timeseriesPanel(
    title='Fetch Latency',
    expr='histogram_quantile(0.99, sum by (le,instance,shard) (rate(redpanda_kafka_request_latency_seconds_bucket{instance=~"[[node]]",exported_instance=~"[[exported_node]]",shard=~"[[node_shard]]",redpanda_request=~"consume",redpanda_cloud_data_cluster_name=~"[[data_cluster]]"}[1m])))',
    gridPos={ h: 9, w: 8, x: 0, y: 28 },
    legendFormat='p99 - Pod: {{pod}}, Node: {{instance}}, Shard: {{shard}}',
    unit='s',
  ),
])

local grafana = import 'grafonnet/grafana.libsonnet';
local prometheus = grafana.prometheus;
local statPanel = grafana.statPanel;
local gaugePanel = grafana.gaugePanel;
local graphPanel = grafana.graphPanel;

{
  // Helper function to create stat panels with common settings
  statPanel(
    title,
    expr,
    gridPos,
    unit='short',
    colorMode='value',
    graphMode='none',
    thresholds=[
      { color: 'green', value: null },
    ],
  ):: statPanel.new(
    title=title,
    datasource='$DS_PROMETHEUS',
    unit=unit,
    reducerFunction='lastNotNull',
    graphMode=graphMode,
    colorMode=colorMode,
  ).addTarget(
    prometheus.target(
      expr,
      legendFormat='',
    )
  ) + {
    gridPos: gridPos,
    fieldConfig+: {
      defaults+: {
        thresholds+: {
          mode: 'absolute',
          steps: thresholds,
        },
      },
    },
    options+: {
      textMode: 'auto',
      orientation: 'horizontal',
      justifyMode: 'auto',
    },
    transparent: true,
  },

  // Helper function to create gauge panels with common settings
  gaugePanel(
    title,
    expr,
    gridPos,
    unit='short',
    min=0,
    max=100,
    thresholds=[
      { color: 'green', value: null },
    ],
  ):: gaugePanel.new(
    title=title,
    datasource='$DS_PROMETHEUS',
    unit=unit,
    min=min,
    max=max,
    reducerFunction='lastNotNull',
  ).addTarget(
    prometheus.target(
      expr,
      legendFormat='Pod: {{pod}}, Node: {{instance}}, Shard: {{shard}}',
    )
  ) + {
    gridPos: gridPos,
    fieldConfig+: {
      defaults+: {
        thresholds+: {
          mode: 'absolute',
          steps: thresholds,
        },
      },
    },
    options+: {
      showThresholdLabels: false,
      showThresholdMarkers: true,
      orientation: 'auto',
    },
  },

  // Helper function to create timeseries panels with common settings
  timeseriesPanel(
    title,
    expr,
    gridPos,
    legendFormat='',
    unit='short',
    description='',
    interval='1m',
    min=null,
  ):: graphPanel.new(
    title=title,
    datasource='$DS_PROMETHEUS',
    description=description,
    format=unit,
    min=min,
    interval=interval,
    legend_show=true,
    legend_values=false,
    legend_alignAsTable=false,
    legend_current=false,
    legend_avg=false,
    legend_max=false,
    legend_min=false,
    fill=0,
    linewidth=1,
  ).addTarget(
    prometheus.target(
      expr,
      legendFormat=legendFormat,
      intervalFactor=1,
    )
  ) + {
    type: 'timeseries',
    gridPos: gridPos,
    fieldConfig: {
      defaults: {
        color: {
          mode: 'palette-classic',
        },
        custom: {
          axisCenteredZero: false,
          axisColorMode: 'text',
          axisLabel: '',
          axisPlacement: 'auto',
          barAlignment: 0,
          drawStyle: 'line',
          fillOpacity: 0,
          gradientMode: 'none',
          hideFrom: {
            legend: false,
            tooltip: false,
            viz: false,
          },
          lineInterpolation: 'linear',
          lineWidth: 1,
          pointSize: 5,
          scaleDistribution: {
            type: 'linear',
          },
          showPoints: 'auto',
          spanNulls: false,
          stacking: {
            group: 'A',
            mode: 'none',
          },
          thresholdsStyle: {
            mode: 'off',
          },
        },
        mappings: [],
        thresholds: {
          mode: 'absolute',
          steps: [
            {
              color: 'green',
              value: null,
            },
          ],
        },
        unit: unit,
      },
      overrides: [],
    },
    options: {
      legend: {
        calcs: [],
        displayMode: 'list',
        placement: 'bottom',
        showLegend: true,
      },
      tooltip: {
        mode: 'single',
        sort: 'none',
      },
    },
  },

  // Helper function to create table panels
  tablePanel(
    title,
    expr,
    gridPos,
    transformations=[],
  ):: {
    type: 'table',
    title: title,
    datasource: {
      type: 'prometheus',
      uid: '${DS_PROMETHEUS}',
    },
    gridPos: gridPos,
    targets: [
      {
        datasource: {
          type: 'prometheus',
          uid: '${DS_PROMETHEUS}',
        },
        expr: expr,
        format: 'table',
        instant: true,
        refId: 'A',
      },
    ],
    transformations: transformations,
    options: {
      showHeader: true,
      sortBy: [],
    },
    fieldConfig: {
      defaults: {
        custom: {
          align: 'auto',
          displayMode: 'auto',
        },
      },
      overrides: [],
    },
  },
}

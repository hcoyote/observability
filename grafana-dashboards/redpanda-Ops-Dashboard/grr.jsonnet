// Grizzly configuration file
// This file tells Grizzly how to manage your dashboards

local dashboard = import 'dashboard.jsonnet';

{
  // Dashboard resource definition for Grizzly
  'Dashboard/redpanda-ops.json': dashboard,
}

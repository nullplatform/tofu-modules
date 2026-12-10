resource "nullplatform_provider_config" "prometheus" {
  nrn  = var.nrn
  type = "prometheus"
  # metrics_provider is a constant of the prometheus specification
  # ("prometheusmetrics"), which the API stores whether or not it is sent.
  attributes = jsonencode({
    metrics_provider = "prometheusmetrics"
    server = {
      url = local.prometheus_server_url
    }
  })
  dimensions = var.dimensions

  lifecycle {
    ignore_changes = [attributes]
  }
}

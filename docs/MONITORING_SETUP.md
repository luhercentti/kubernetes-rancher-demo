# Monitoring Setup Guide

This guide explains how to enable and use monitoring in your Rancher cluster using Prometheus and Grafana.

## Enable Monitoring in Rancher

### Using Rancher UI

1. Navigate to **Cluster Explorer**
2. Click on **Cluster Tools** in the left sidebar (bottom section)
3. Find **Monitoring** and click **Install**
4. Configure options:
   - **Prometheus Resources**: CPU/Memory for Prometheus
   - **Enable Persistent Storage**: Recommended for production
   - **Grafana**: Keep enabled
5. Click **Install**
6. Wait 5-10 minutes for all components to deploy

### Using Helm (Alternative)

```bash
# Add rancher-charts repo
helm repo add rancher-charts https://charts.rancher.io
helm repo update

# Install monitoring
helm install rancher-monitoring rancher-charts/rancher-monitoring \
  --namespace cattle-monitoring-system \
  --create-namespace \
  --set prometheus.prometheusSpec.resources.requests.cpu=750m \
  --set prometheus.prometheusSpec.resources.requests.memory=2Gi
```

## Verify Installation

```bash
# Check pods
kubectl get pods -n cattle-monitoring-system

# Expected pods:
# - prometheus-operator
# - prometheus-server
# - alertmanager
# - grafana
# - kube-state-metrics
# - node-exporter

# Wait for all pods to be Running
kubectl wait --for=condition=ready pod \
  -l app.kubernetes.io/name=grafana \
  -n cattle-monitoring-system \
  --timeout=300s
```

## Access Grafana

### Method 1: Via Rancher UI

1. Go to **Cluster Tools** > **Monitoring**
2. Click on the **Grafana** link
3. Login with admin credentials (get from secret)

### Method 2: Port Forward

```bash
# Get Grafana admin password
kubectl get secret -n cattle-monitoring-system \
  rancher-monitoring-grafana \
  -o jsonpath='{.data.admin-password}' | base64 -d
echo

# Port forward
kubectl port-forward -n cattle-monitoring-system \
  svc/rancher-monitoring-grafana 3000:80

# Access at: http://localhost:3000
# Username: admin
# Password: <from above command>
```

## Access Prometheus

```bash
# Port forward to Prometheus
kubectl port-forward -n cattle-monitoring-system \
  svc/rancher-monitoring-prometheus 9090:9090

# Access at: http://localhost:9090
```

## Default Dashboards

After enabling monitoring, Rancher provides several built-in dashboards:

### In Rancher UI:

1. **Cluster Dashboard**: Overview of cluster metrics
2. **Workload Metrics**: CPU/Memory for deployments
3. **Pod Metrics**: Individual pod performance
4. **Node Metrics**: Node-level resource usage

### In Grafana:

- Kubernetes / Compute Resources / Cluster
- Kubernetes / Compute Resources / Namespace
- Kubernetes / Compute Resources / Node
- Kubernetes / Compute Resources / Pod
- Kubernetes / Compute Resources / Workload

## Create Custom Dashboard

### Example: Application Dashboard

1. Access Grafana
2. Click **+** > **Dashboard** > **Add new panel**
3. Use PromQL queries like:

```promql
# Pod CPU usage
sum(rate(container_cpu_usage_seconds_total{namespace="my-app"}[5m])) by (pod)

# Pod memory usage
sum(container_memory_usage_bytes{namespace="my-app"}) by (pod)

# HTTP requests per second
rate(http_requests_total{namespace="my-app"}[5m])
```

4. Configure visualization (Graph, Gauge, Table, etc.)
5. Save the dashboard

## Common PromQL Queries

### Cluster-Level Metrics

```promql
# Cluster CPU usage
1 - avg(rate(node_cpu_seconds_total{mode="idle"}[5m]))

# Cluster memory usage percentage
(1 - sum(node_memory_MemAvailable_bytes) / sum(node_memory_MemTotal_bytes)) * 100

# Cluster disk usage
(sum(node_filesystem_size_bytes) - sum(node_filesystem_avail_bytes)) / sum(node_filesystem_size_bytes) * 100

# Pods running
sum(kube_pod_status_phase{phase="Running"})

# Pods by namespace
count(kube_pod_info) by (namespace)
```

### Node-Level Metrics

```promql
# Node CPU usage
100 - (avg by (instance) (rate(node_cpu_seconds_total{mode="idle"}[5m])) * 100)

# Node memory usage
(node_memory_MemTotal_bytes - node_memory_MemAvailable_bytes) / node_memory_MemTotal_bytes * 100

# Node disk I/O
rate(node_disk_read_bytes_total[5m])
rate(node_disk_written_bytes_total[5m])

# Node network traffic
rate(node_network_receive_bytes_total[5m])
rate(node_network_transmit_bytes_total[5m])
```

### Pod-Level Metrics

```promql
# Pod CPU usage
sum(rate(container_cpu_usage_seconds_total{pod="my-pod"}[5m]))

# Pod memory usage
sum(container_memory_usage_bytes{pod="my-pod"})

# Pod restart count
kube_pod_container_status_restarts_total{pod="my-pod"}

# Pod CPU throttling
sum(rate(container_cpu_cfs_throttled_seconds_total{pod="my-pod"}[5m]))
```

### Application-Level Metrics

```promql
# HTTP request rate
rate(http_requests_total[5m])

# HTTP error rate
rate(http_requests_total{status=~"5.."}[5m])

# Request duration (95th percentile)
histogram_quantile(0.95, rate(http_request_duration_seconds_bucket[5m]))

# Database connection pool
db_connections{state="active"}
```

## Setting Up Alerts

### Create Alert Rules

Create a PrometheusRule custom resource:

```yaml
apiVersion: monitoring.coreos.com/v1
kind: PrometheusRule
metadata:
  name: my-app-alerts
  namespace: cattle-monitoring-system
  labels:
    release: rancher-monitoring
spec:
  groups:
  - name: my-app
    interval: 30s
    rules:
    # High CPU Alert
    - alert: HighCPUUsage
      expr: |
        (sum(rate(container_cpu_usage_seconds_total{namespace="my-app"}[5m])) 
        / sum(kube_pod_container_resource_limits{resource="cpu",namespace="my-app"})) * 100 > 80
      for: 5m
      labels:
        severity: warning
        namespace: my-app
      annotations:
        summary: "High CPU usage in my-app namespace"
        description: "CPU usage is above 80% for 5 minutes"
    
    # High Memory Alert
    - alert: HighMemoryUsage
      expr: |
        (sum(container_memory_usage_bytes{namespace="my-app"}) 
        / sum(kube_pod_container_resource_limits{resource="memory",namespace="my-app"})) * 100 > 80
      for: 5m
      labels:
        severity: warning
        namespace: my-app
      annotations:
        summary: "High memory usage in my-app namespace"
        description: "Memory usage is above 80% for 5 minutes"
    
    # Pod Restart Alert
    - alert: PodRestarting
      expr: rate(kube_pod_container_status_restarts_total{namespace="my-app"}[15m]) > 0
      for: 5m
      labels:
        severity: warning
        namespace: my-app
      annotations:
        summary: "Pod is restarting frequently"
        description: "Pod {{ $labels.pod }} has restarted {{ $value }} times"
    
    # Pod Down Alert
    - alert: PodDown
      expr: kube_pod_status_phase{phase="Running",namespace="my-app"} == 0
      for: 5m
      labels:
        severity: critical
        namespace: my-app
      annotations:
        summary: "Pod is down"
        description: "Pod {{ $labels.pod }} in namespace {{ $labels.namespace }} is down"
```

Apply the alert:

```bash
kubectl apply -f monitoring/alerts.yaml
```

### Configure Alert Receivers

Edit the Alertmanager configuration:

```bash
kubectl edit secret -n cattle-monitoring-system \
  alertmanager-rancher-monitoring-alertmanager
```

Or create a ConfigMap:

```yaml
apiVersion: v1
kind: Secret
metadata:
  name: alertmanager-rancher-monitoring-alertmanager
  namespace: cattle-monitoring-system
type: Opaque
stringData:
  alertmanager.yaml: |
    global:
      resolve_timeout: 5m
    
    route:
      group_by: ['alertname', 'cluster', 'service']
      group_wait: 10s
      group_interval: 10s
      repeat_interval: 12h
      receiver: 'default'
      routes:
      - match:
          severity: critical
        receiver: 'critical'
      - match:
          severity: warning
        receiver: 'warning'
    
    receivers:
    - name: 'default'
      webhook_configs:
      - url: 'http://localhost:5001/'
    
    - name: 'critical'
      slack_configs:
      - api_url: 'YOUR_SLACK_WEBHOOK_URL'
        channel: '#alerts-critical'
        title: '{{ .GroupLabels.alertname }}'
        text: '{{ range .Alerts }}{{ .Annotations.description }}{{ end }}'
    
    - name: 'warning'
      email_configs:
      - to: 'alerts@example.com'
        from: 'prometheus@example.com'
        smarthost: 'smtp.gmail.com:587'
        auth_username: 'prometheus@example.com'
        auth_password: 'YOUR_PASSWORD'
```

## ServiceMonitor for Custom Apps

To monitor your own applications, create a ServiceMonitor:

```yaml
apiVersion: monitoring.coreos.com/v1
kind: ServiceMonitor
metadata:
  name: my-app-monitor
  namespace: my-app
  labels:
    release: rancher-monitoring
spec:
  selector:
    matchLabels:
      app: my-app
  endpoints:
  - port: metrics
    interval: 30s
    path: /metrics
```

Your app must expose Prometheus metrics on `/metrics` endpoint.

## Example: Instrument a Go Application

```go
package main

import (
    "net/http"
    "github.com/prometheus/client_golang/prometheus"
    "github.com/prometheus/client_golang/prometheus/promhttp"
)

var (
    httpRequestsTotal = prometheus.NewCounterVec(
        prometheus.CounterOpts{
            Name: "http_requests_total",
            Help: "Total number of HTTP requests",
        },
        []string{"method", "endpoint", "status"},
    )
)

func init() {
    prometheus.MustRegister(httpRequestsTotal)
}

func main() {
    http.HandleFunc("/", func(w http.ResponseWriter, r *http.Request) {
        httpRequestsTotal.WithLabelValues(r.Method, r.URL.Path, "200").Inc()
        w.Write([]byte("Hello World"))
    })
    
    // Expose metrics endpoint
    http.Handle("/metrics", promhttp.Handler())
    
    http.ListenAndServe(":8080", nil)
}
```

## Useful Commands

```bash
# Check monitoring pods
kubectl get pods -n cattle-monitoring-system

# View Prometheus targets
kubectl port-forward -n cattle-monitoring-system \
  svc/rancher-monitoring-prometheus 9090:9090
# Then visit: http://localhost:9090/targets

# View Prometheus config
kubectl get prometheus -n cattle-monitoring-system \
  rancher-monitoring-prometheus -o yaml

# View ServiceMonitors
kubectl get servicemonitors --all-namespaces

# View PrometheusRules
kubectl get prometheusrules --all-namespaces

# Check Alertmanager status
kubectl logs -n cattle-monitoring-system \
  alertmanager-rancher-monitoring-alertmanager-0
```

## Troubleshooting

### Metrics Not Showing

1. Check if monitoring is installed:
```bash
kubectl get pods -n cattle-monitoring-system
```

2. Verify ServiceMonitor exists:
```bash
kubectl get servicemonitor -n <namespace>
```

3. Check Prometheus targets:
```bash
kubectl port-forward -n cattle-monitoring-system \
  svc/rancher-monitoring-prometheus 9090:9090
# Visit: http://localhost:9090/targets
```

### High Resource Usage

Reduce scrape interval and retention:

```yaml
prometheus:
  prometheusSpec:
    retention: 7d  # Reduce from default
    scrapeInterval: 60s  # Increase from 30s
    resources:
      limits:
        cpu: 1000m
        memory: 2Gi
```

### Grafana Not Accessible

```bash
# Check Grafana pod
kubectl get pods -n cattle-monitoring-system -l app.kubernetes.io/name=grafana

# Check logs
kubectl logs -n cattle-monitoring-system \
  -l app.kubernetes.io/name=grafana

# Restart Grafana
kubectl rollout restart deployment/rancher-monitoring-grafana \
  -n cattle-monitoring-system
```

## Best Practices

1. **Set Resource Limits**: Always configure resource requests/limits for Prometheus
2. **Use Persistent Storage**: Enable PVCs for production to retain metrics
3. **Configure Retention**: Set appropriate retention period (7-30 days)
4. **Alert Routing**: Route critical alerts to appropriate channels
5. **ServiceMonitors**: Use ServiceMonitors instead of manual Prometheus config
6. **Label Consistently**: Use consistent labels across resources
7. **Test Alerts**: Regularly test alert rules and receivers
8. **Document Queries**: Document custom PromQL queries and dashboards
9. **Monitor the Monitors**: Set alerts for Prometheus and Grafana health
10. **Regular Reviews**: Periodically review and clean up unused alerts

## Resources

- [Prometheus Documentation](https://prometheus.io/docs/)
- [Grafana Documentation](https://grafana.com/docs/)
- [PromQL Cheat Sheet](https://promlabs.com/promql-cheat-sheet/)
- [Rancher Monitoring Guide](https://ranchermanager.docs.rancher.com/integrations-in-rancher/monitoring-and-alerting)

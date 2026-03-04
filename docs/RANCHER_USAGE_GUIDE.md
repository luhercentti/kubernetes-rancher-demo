# Rancher Usage Guide - Common Workflows

This guide covers typical Rancher use cases and workflows that you'll encounter in real-world scenarios.

## Table of Contents

1. [Initial Setup & Access](#initial-setup--access)
2. [Cluster Management](#cluster-management)
3. [Project & Namespace Management](#project--namespace-management)
4. [Application Deployment](#application-deployment)
5. [User & Access Management (RBAC)](#user--access-management-rbac)
6. [Monitoring & Alerting](#monitoring--alerting)
7. [Backup & Disaster Recovery](#backup--disaster-recovery)
8. [Multi-Cluster Management](#multi-cluster-management)

---

## Initial Setup & Access

### First Login

1. Access Rancher at `https://$(minikube ip).sslip.io` or `https://localhost:8443`
2. Accept the self-signed certificate warning
3. Login with default credentials:
   - Username: `admin`
   - Password: `admin`
4. Set a new password when prompted
5. Configure the Server URL (keep the default or set your preference)

### Dashboard Overview

After login, you'll see the Rancher dashboard with:
- **Cluster Management**: Manage and import clusters
- **Continuous Delivery**: GitOps with Fleet
- **Apps**: Deploy applications from catalogs
- **Users & Authentication**: Manage users and auth providers
- **Global Settings**: Configure Rancher settings

---

## Cluster Management

### Viewing Cluster Details

1. Navigate to **Cluster Management** from the main menu
2. Click on your cluster name (`local` for the embedded cluster)
3. View cluster metrics, nodes, and health status

### Cluster Explorer

The Cluster Explorer is your main interface for working with Kubernetes resources:

1. From **Cluster Management**, click **Explore** on your cluster
2. This opens the Cluster Explorer with:
   - **Workloads**: Deployments, StatefulSets, DaemonSets, Jobs
   - **Service Discovery**: Services, Ingresses
   - **Storage**: PersistentVolumes, StorageClasses
   - **ConfigMaps & Secrets**
   - **More Resources**: All Kubernetes resources

### Monitoring Cluster Health

```bash
# Via CLI - Check cluster conditions
kubectl get nodes
kubectl top nodes
kubectl get pods --all-namespaces

# Via Rancher UI
# 1. Go to Cluster Explorer
# 2. View "Cluster Dashboard" for metrics
# 3. Check "Nodes" for node health
```

---

## Project & Namespace Management

### Understanding Projects

Projects are a Rancher concept that group namespaces together for:
- Resource quotas
- Access control (RBAC)
- Network policies
- Pod security policies

### Creating a Project

1. In **Cluster Explorer**, go to **Projects/Namespaces**
2. Click **Create Project**
3. Configure:
   - **Name**: e.g., "Development"
   - **Description**: Optional
   - **Resource Quotas**: Set CPU/Memory limits
   - **Container Default Resource Limit**: Set default requests/limits
4. Click **Create**

### Creating a Namespace

1. Go to **Projects/Namespaces**
2. Click **Create Namespace**
3. Fill in:
   - **Name**: e.g., "my-app"
   - **Project**: Select a project
   - **Labels**: Optional metadata
4. Click **Create**

### Setting Resource Quotas

```bash
# Via CLI
kubectl create namespace my-app
kubectl create quota my-quota \
  --hard=cpu=2,memory=4Gi,pods=10 \
  -n my-app

# Via Rancher UI
# 1. Go to Projects/Namespaces
# 2. Select your project > Edit Config
# 3. Set Resource Quotas
```

---

## Application Deployment

### Method 1: Using Rancher UI (Recommended for beginners)

#### Deploy from Container Image

1. Go to **Cluster Explorer** > **Workload** > **Deployments**
2. Click **Create**
3. Fill in the form:
   - **Name**: `nginx-app`
   - **Namespace**: Select namespace
   - **Container Image**: `nginx:latest`
   - **Ports**: Add port 80
   - **Replicas**: 3
4. Click **Create**

#### Create a Service

1. Go to **Service Discovery** > **Services**
2. Click **Create**
3. Configure:
   - **Name**: `nginx-service`
   - **Namespace**: Same as deployment
   - **Type**: LoadBalancer
   - **Selectors**: Match your deployment labels
   - **Ports**: Port 80 → Target Port 80
4. Click **Create**

### Method 2: Using YAML Files

1. Go to **Cluster Explorer** > **Workload** > **Deployments**
2. Click **Import YAML**
3. Paste your YAML content or upload a file
4. Click **Import**

Example from this repo:
```bash
kubectl apply -f examples/nginx-deployment.yaml
kubectl apply -f examples/webapp-demo.yaml
```

### Method 3: Using Helm Charts

#### Via Rancher UI

1. Go to **Apps** > **Charts**
2. Search for an application (e.g., "wordpress")
3. Click on the chart
4. Click **Install**
5. Configure:
   - **Namespace**: Create or select existing
   - **Name**: Release name
   - **Values**: Customize via form or YAML
6. Click **Install**

#### Via CLI

```bash
# Add a Helm repo
helm repo add bitnami https://charts.bitnami.com/bitnami
helm repo update

# Install a chart
helm install my-wordpress bitnami/wordpress \
  --namespace wordpress \
  --create-namespace \
  --set wordpressUsername=admin \
  --set wordpressPassword=password

# View in Rancher UI
# Go to Apps > Installed Apps
```

### Method 4: Continuous Delivery with Fleet (GitOps)

1. Go to **Continuous Delivery** > **Git Repos**
2. Click **Create**
3. Configure:
   - **Name**: `my-app-repo`
   - **Repository URL**: Your git repository
   - **Branch**: `main`
   - **Paths**: Directory containing Kubernetes manifests
4. Click **Create**

Fleet will automatically deploy and sync your applications.

---

## User & Access Management (RBAC)

### Creating Users

1. Navigate to **Users & Authentication** > **Users**
2. Click **Create**
3. Fill in:
   - **Username**: `developer1`
   - **Display Name**: Optional
   - **Password**: Set a secure password
   - **Global Permissions**: Start with "User" (minimal permissions)
4. Click **Create**

### Assigning Cluster Roles

1. Go to **Cluster Management** > Select Cluster
2. Click on **Cluster Members**
3. Click **Add**
4. Select:
   - **User**: The user to add
   - **Cluster Role**: Choose from:
     - **Cluster Owner**: Full cluster access
     - **Cluster Member**: Can view cluster
     - **Custom**: Create custom roles
5. Click **Create**

### Assigning Project Roles

1. In **Cluster Explorer**, go to **Projects/Namespaces**
2. Select a Project > Click the **⋮** menu > **Edit Config**
3. Go to **Members** tab
4. Click **Add**
5. Select:
   - **User**: The user to add
   - **Role**: Choose from:
     - **Project Owner**: Full project access
     - **Project Member**: Can deploy apps
     - **Read Only**: View only
     - **Custom**: Create custom roles
6. Click **Save**

### Creating Custom Roles

1. Go to **Users & Authentication** > **Roles**
2. Select role type (Cluster, Project, or Global)
3. Click **Create**
4. Configure:
   - **Name**: `developer-role`
   - **Grant Resources**: Select allowed resources
   - **Verbs**: Select allowed actions (get, list, create, update, delete)
5. Click **Create**

---

## Monitoring & Alerting

### Enable Monitoring

1. Go to **Cluster Explorer** > **Cluster Tools** (bottom left)
2. Find **Monitoring** and click **Install**
3. Configure:
   - **Prometheus Resources**: Set CPU/Memory
   - **Persistent Storage**: Enable for production
   - **Grafana**: Keep enabled
4. Click **Install**
5. Wait 5-10 minutes for deployment

### Viewing Metrics

After monitoring is enabled:

1. **Cluster Dashboard**: Real-time cluster metrics
2. **Workload Metrics**: Go to any deployment > View "Metrics" tab
3. **Grafana**: Access via **Cluster Tools** > **Monitoring** > Grafana link

### Creating Alerts

1. Go to **Cluster Explorer** > **Monitoring** > **Alertmanager Configs**
2. Configure receivers (email, Slack, PagerDuty)
3. Create alert rules:
   - Go to **PrometheusRules**
   - Click **Create**
   - Define PromQL queries

Example alert for high CPU:
```yaml
apiVersion: monitoring.coreos.com/v1
kind: PrometheusRule
metadata:
  name: high-cpu-alert
  namespace: cattle-monitoring-system
spec:
  groups:
  - name: cpu-alerts
    rules:
    - alert: HighCPUUsage
      expr: (100 - (avg by (instance) (irate(node_cpu_seconds_total{mode="idle"}[5m])) * 100)) > 80
      for: 5m
      labels:
        severity: warning
      annotations:
        summary: "High CPU usage detected"
        description: "CPU usage is above 80% for 5 minutes"
```

---

## Backup & Disaster Recovery

### Rancher Backup & Restore

Install the Rancher Backup operator:

1. Go to **Cluster Explorer** > **Cluster Tools**
2. Find **Backup & Restore** and click **Install**
3. Click **Install**

### Creating Backups

```bash
# Via CLI - Create a backup
kubectl apply -f - <<EOF
apiVersion: resources.cattle.io/v1
kind: Backup
metadata:
  name: rancher-backup-$(date +%Y%m%d)
  namespace: cattle-resources-system
spec:
  resourceSetName: rancher-resource-set
  storageLocation:
    persistentVolumeClaim:
      claimName: rancher-backup-pvc
EOF

# Via Rancher UI
# 1. Go to Cluster Explorer > Rancher Backups
# 2. Click "Create" > "Backup"
# 3. Configure and click "Create"
```

### Restoring from Backup

1. Go to **Cluster Explorer** > **Rancher Backups**
2. Click **Create** > **Restore**
3. Select the backup file
4. Click **Create**

### etcd Snapshots

```bash
# For RKE clusters (not needed for minikube)
# Rancher automatically manages etcd snapshots
# Configure in: Cluster Management > Edit Cluster > etcd
```

---

## Multi-Cluster Management

### Creating a Second Cluster (Simulation)

```bash
# Create a second minikube cluster
minikube start -p cluster2 \
  --driver=docker \
  --cpus=2 \
  --memory=4096 \
  --kubernetes-version=v1.28.3
```

### Importing a Cluster into Rancher

1. In **Cluster Management**, click **Import Existing**
2. Select **Generic** cluster type
3. Give it a name: `cluster2`
4. Click **Create**
5. Copy the kubectl command provided
6. Run it on the cluster you want to import:

```bash
# Switch to cluster2 context
kubectl config use-context cluster2

# Run the import command from Rancher UI
# (It will look like this)
kubectl apply -f https://<rancher-url>/v3/import/<token>.yaml

# Verify import
kubectl get pods -n cattle-system
```

### Managing Multiple Clusters

Once imported, you can:

1. **Switch between clusters**: Use the cluster dropdown in top left
2. **Deploy to multiple clusters**: Use Fleet for GitOps
3. **Consistent RBAC**: Apply same users/roles across clusters
4. **Centralized monitoring**: View all cluster metrics in one place

### Multi-Cluster App Deployment with Fleet

1. Create a Fleet GitRepo targeting multiple clusters
2. Use cluster selectors to control deployment
3. Example Fleet configuration:

```yaml
# fleet.yaml
defaultNamespace: my-app
targetCustomizations:
- name: production
  clusterSelector:
    matchLabels:
      env: production
  helm:
    values:
      replicas: 5
      
- name: development
  clusterSelector:
    matchLabels:
      env: development
  helm:
    values:
      replicas: 1
```

---

## Common Operations Cheat Sheet

### Quick Deploy via kubectl

```bash
# Deploy nginx example
kubectl apply -f examples/nginx-deployment.yaml

# Check status
kubectl get deployments -n demo-apps
kubectl get pods -n demo-apps
kubectl get svc -n demo-apps

# Access the service
minikube service nginx-demo -n demo-apps
```

### Scaling Applications

```bash
# Via CLI
kubectl scale deployment nginx-demo --replicas=5 -n demo-apps

# Via Rancher UI
# 1. Go to Workloads > Deployments
# 2. Click on deployment
# 3. Click "⋮" menu > "Edit Config"
# 4. Change replicas > Save
```

### Viewing Logs

```bash
# Via CLI
kubectl logs -n demo-apps deployment/nginx-demo --tail=100

# Via Rancher UI
# 1. Go to Workloads > Pods
# 2. Click on a pod
# 3. Click "View Logs" button
```

### Executing Commands in Pods

```bash
# Via CLI
kubectl exec -it -n demo-apps <pod-name> -- sh

# Via Rancher UI
# 1. Go to Workloads > Pods
# 2. Click on a pod
# 3. Click "Execute Shell" button (⋮ menu)
```

### Troubleshooting

```bash
# Check pod events
kubectl describe pod <pod-name> -n <namespace>

# Check deployment status
kubectl rollout status deployment/<name> -n <namespace>

# Check resource usage
kubectl top pods -n <namespace>
kubectl top nodes

# View all resources in namespace
kubectl get all -n <namespace>
```

---

## Best Practices

1. **Projects for Organization**: Use projects to group related namespaces
2. **Resource Quotas**: Always set quotas to prevent resource exhaustion
3. **RBAC**: Follow principle of least privilege
4. **Monitoring**: Enable monitoring from day one
5. **Backups**: Schedule regular backups of Rancher and applications
6. **Labels**: Use consistent labeling for resources
7. **Documentation**: Document your cluster configurations and workflows
8. **Updates**: Keep Rancher and Kubernetes versions up to date
9. **Security**: Use secrets for sensitive data, enable Pod Security Policies
10. **GitOps**: Use Fleet for production deployments

---

## Next Steps

Now that you understand common Rancher workflows, try:

1. Deploy the example applications in the `examples/` directory
2. Create multiple projects with different resource quotas
3. Set up monitoring and create custom dashboards
4. Practice RBAC by creating users with different permission levels
5. Experiment with Fleet for GitOps deployments
6. Import a second cluster and practice multi-cluster management
7. Create backup and restore procedures
8. Explore the Rancher App Catalog and deploy Helm charts

## Useful Resources

- [Rancher Documentation](https://ranchermanager.docs.rancher.com/)
- [Rancher Academy](https://www.rancher.academy/)
- [Rancher Community](https://rancher.com/community)
- [Rancher Forums](https://forums.rancher.com/)

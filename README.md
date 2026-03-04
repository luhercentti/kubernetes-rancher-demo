# Kubernetes + Rancher Local Lab (Apple Silicon)

This repository contains a complete setup for running Rancher on Kubernetes locally using Minikube on Apple Silicon Macs.

## 🎯 Overview

This lab demonstrates:
- Setting up Kubernetes locally with Minikube on Apple Silicon
- Installing Rancher for Kubernetes management
- Common Rancher use cases and workflows
- Multi-cluster management simulation
- Application deployment through Rancher
- Monitoring and management capabilities

## 📋 Prerequisites

- macOS with Apple Silicon (M1/M2/M3)
- Homebrew installed
- At least 8GB RAM available
- 20GB free disk space

## 🚀 Quick Start

### 1. Install Required Tools

```bash
# Install using the setup script
./scripts/install-dependencies.sh
```

Or manually:

```bash
# Install Docker Desktop for Mac (Apple Silicon version)
# Download from: https://www.docker.com/products/docker-desktop/

# Install Minikube
brew install minikube

# Install kubectl
brew install kubectl

# Install Helm
brew install helm
```

### 2. Start Minikube Cluster

```bash
# Start Minikube with recommended settings for Rancher
./scripts/start-minikube.sh
```

Or manually:

```bash
minikube start \
  --driver=docker \
  --cpus=4 \
  --memory=8192 \
  --disk-size=20g \
  --kubernetes-version=v1.29.2
```

### 3. Install Rancher

```bash
# Install Rancher using the automated script
./scripts/install-rancher.sh
```

This will:
- Add the Rancher Helm repository
- Create the cattle-system namespace
- Install cert-manager
- Deploy Rancher with self-signed certificates
- Display the access URL and credentials

### 4. Access Rancher UI

After installation completes (5-10 minutes), access Rancher:

```bash
# Get the Rancher URL
echo "https://$(minikube ip).sslip.io"

# Or use port-forward
kubectl -n cattle-system port-forward svc/rancher 8443:443
# Then access: https://localhost:8443
```

Default credentials will be displayed by the installation script.

## 📚 Rancher Use Cases & Demos

### Use Case 1: Cluster Management
- Import and manage multiple Kubernetes clusters
- Monitor cluster health and resources
- Upgrade Kubernetes versions

### Use Case 2: Application Deployment
- Deploy applications using Rancher catalog
- Use Helm charts through Rancher UI
- Deploy custom workloads

### Use Case 3: User & Access Management
- Create projects and namespaces
- Configure RBAC policies
- Manage user permissions

### Use Case 4: Monitoring & Logging
- Enable Prometheus monitoring
- Set up Grafana dashboards
- Configure alerting rules

## 🔧 Common Operations

### Deploy a Sample Application

```bash
# Deploy a sample nginx application
kubectl apply -f examples/nginx-deployment.yaml

# Or use Rancher UI:
# 1. Navigate to Cluster > Projects/Namespaces
# 2. Select default project
# 3. Click "Deploy" > "Service"
# 4. Fill in the details and deploy
```

### Create Additional Clusters (Optional)

```bash
# Create a second minikube cluster to demonstrate multi-cluster management
minikube start -p cluster2 --driver=docker --cpus=2 --memory=4096

# Import it into Rancher through the UI
```

### Access Kubernetes Dashboard

```bash
# Enable dashboard addon
minikube addons enable dashboard

# Access the dashboard
minikube dashboard
```

## 🧹 Cleanup

```bash
# Stop Rancher and delete the cluster
./scripts/cleanup.sh

# Or manually
minikube delete
```

## 📖 Learning Resources

### Rancher Common Workflows

1. **Project & Namespace Management**
   - Projects are Rancher's way to group namespaces
   - Control resource quotas at project level
   - Manage user access per project

2. **App Catalog**
   - Deploy applications from Rancher's app catalog
   - Add custom Helm repositories
   - Manage application lifecycle

3. **Continuous Delivery**
   - Use Rancher Fleet for GitOps
   - Deploy applications across multiple clusters
   - Manage configurations with git

4. **Backup & Restore**
   - Configure etcd snapshots
   - Backup Rancher configuration
   - Disaster recovery procedures

## 🛠️ Troubleshooting

### Rancher Pods Not Starting

```bash
# Check pod status
kubectl get pods -n cattle-system

# Check pod logs
kubectl logs -n cattle-system -l app=rancher

# Check cert-manager
kubectl get pods -n cert-manager
```

### Cannot Access Rancher UI

```bash
# Verify Rancher service
kubectl get svc -n cattle-system rancher

# Check if pods are ready
kubectl get pods -n cattle-system

# Use port-forward as alternative
kubectl -n cattle-system port-forward svc/rancher 8443:443
```

### Minikube Issues on Apple Silicon

```bash
# If using Podman instead of Docker:
minikube start --driver=podman

# Check minikube status
minikube status

# View minikube logs
minikube logs
```

## 📝 Architecture

```
┌─────────────────────────────────────────┐
│         MacOS (Apple Silicon)           │
│                                         │
│  ┌───────────────────────────────────┐ │
│  │     Docker Desktop / Podman       │ │
│  │                                   │ │
│  │  ┌─────────────────────────────┐ │ │
│  │  │      Minikube Cluster       │ │ │
│  │  │                             │ │ │
│  │  │  ┌───────────────────────┐ │ │ │
│  │  │  │   Rancher Server      │ │ │ │
│  │  │  │   (cattle-system)     │ │ │ │
│  │  │  └───────────────────────┘ │ │ │
│  │  │                             │ │ │
│  │  │  ┌───────────────────────┐ │ │ │
│  │  │  │   cert-manager        │ │ │ │
│  │  │  └───────────────────────┘ │ │ │
│  │  │                             │ │ │
│  │  │  ┌───────────────────────┐ │ │ │
│  │  │  │   Demo Applications   │ │ │ │
│  │  │  └───────────────────────┘ │ │ │
│  │  └─────────────────────────────┘ │ │
│  └───────────────────────────────────┘ │
└─────────────────────────────────────────┘
```

## 🔗 Useful Commands

```bash
# Get Rancher admin password
kubectl get secret --namespace cattle-system bootstrap-secret -o go-template='{{.data.bootstrapPassword|base64decode}}{{"\n"}}'

# Get minikube IP
minikube ip

# SSH into minikube node
minikube ssh

# Check Rancher version
kubectl get settings.management.cattle.io server-version -o jsonpath='{.value}'

# Scale Rancher deployment
kubectl scale deployment rancher -n cattle-system --replicas=3
```

## 📚 Additional Resources

- [Rancher Documentation](https://ranchermanager.docs.rancher.com/)
- [Minikube Documentation](https://minikube.sigs.k8s.io/docs/)
- [Kubernetes Documentation](https://kubernetes.io/docs/)
- [Helm Documentation](https://helm.sh/docs/)

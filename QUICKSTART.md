# Quick Start Guide - Get Running in 15 Minutes

This is a condensed guide to get Rancher running on your Mac as quickly as possible.

## Prerequisites Check

```bash
# Check if you have the required tools
which docker   # Should return a path
which brew     # Should return a path
docker ps      # Should work without errors
```

If any fail, install Docker Desktop from [docker.com](https://www.docker.com/products/docker-desktop/).

## 5-Step Installation

### Step 1: Install Dependencies (2 minutes)

```bash
cd /Users/luisangelo.hernandez/Documents/tests/kubernetes-rancher-demo
./scripts/install-dependencies.sh
```

### Step 2: Start Minikube (3 minutes)

```bash
./scripts/start-minikube.sh
```

Wait for the cluster to be ready. You should see:
```
✅ Minikube cluster started successfully!
```

### Step 3: Install Rancher (8-10 minutes)

```bash
./scripts/install-rancher.sh
```

This will install cert-manager and Rancher. Wait for completion.

### Step 4: Access Rancher (1 minute)

Get your Rancher URL:
```bash
echo "https://$(minikube ip).sslip.io"
```

Or use port-forward:
```bash
./scripts/port-forward-rancher.sh
# Access at: https://localhost:8443
```

### Step 5: First Login

1. Open the URL in your browser
2. Accept the security warning (self-signed cert)
3. Login:
   - Username: `admin`
   - Password: `admin`
4. Set a new password
5. Accept the server URL

## What's Next?

### Deploy Your First Application

```bash
# Deploy a simple nginx app
kubectl apply -f examples/nginx-deployment.yaml

# Check the status
kubectl get pods -n demo-apps

# Access it
minikube service nginx-demo -n demo-apps
```

### Explore Rancher UI

1. **Cluster Explorer**: Click "Explore" on your cluster
2. **Workloads**: View your nginx deployment
3. **Service Discovery**: See the nginx service
4. **Projects/Namespaces**: See the demo-apps namespace

### Try More Examples

```bash
# Deploy a web app with Redis
kubectl apply -f examples/webapp-demo.yaml

# Deploy a stateful database
kubectl apply -f examples/statefulset-demo.yaml

# Deploy config demo
kubectl apply -f examples/configmap-secret-demo.yaml
```

## Common Commands

```bash
# Check cluster status
kubectl get nodes
kubectl cluster-info

# View all pods
kubectl get pods --all-namespaces

# Access Rancher logs
kubectl logs -n cattle-system deployment/rancher

# Restart Rancher
kubectl rollout restart deployment/rancher -n cattle-system

# Stop everything
minikube stop

# Start again
minikube start

# Delete everything
minikube delete
```

## Troubleshooting Quick Fixes

### Rancher not accessible

```bash
# Check if pods are running
kubectl get pods -n cattle-system

# Use port-forward
kubectl port-forward -n cattle-system svc/rancher 8443:443
```

### Minikube won't start

```bash
# Delete and recreate
minikube delete
./scripts/start-minikube.sh
```

### Need to reset password

```bash
# Get the bootstrap password
kubectl get secret --namespace cattle-system bootstrap-secret \
  -o go-template='{{.data.bootstrapPassword|base64decode}}{{"\n"}}'
```

## Resource Usage

Expected resource usage:
- **CPU**: 2-4 cores
- **Memory**: 6-8 GB
- **Disk**: 10-15 GB

Check usage:
```bash
docker stats
minikube ssh -- top
```

## Next Steps

1. Read the [Rancher Usage Guide](docs/RANCHER_USAGE_GUIDE.md) for detailed workflows
2. Explore the Rancher UI and familiarize yourself with the interface
3. Deploy the example applications
4. Try creating projects and namespaces
5. Set up monitoring (Cluster Tools > Monitoring)
6. Practice RBAC by creating users and roles

## Clean Up

When done:
```bash
# Stop without deleting
minikube stop

# Delete everything
./scripts/cleanup.sh
```

---

**Need help?** Check the [main README](README.md) or [Troubleshooting Guide](docs/TROUBLESHOOTING.md)

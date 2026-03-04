#!/bin/bash

set -e

echo "🚀 Starting Minikube cluster for Rancher..."
echo "==========================================="
echo ""

# Configuration
CPUS=4
MEMORY=7168
DISK_SIZE=40g
K8S_VERSION=v1.29.2
DRIVER=docker

# Check if minikube is already running
if minikube status &> /dev/null; then
    echo "⚠️  Minikube is already running"
    minikube status
    echo ""
    read -p "Do you want to delete and recreate the cluster? (y/n) " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        echo "🗑️  Deleting existing cluster..."
        minikube delete
    else
        echo "✅ Using existing cluster"
        exit 0
    fi
fi

echo "🔧 Starting Minikube with the following configuration:"
echo "  - Driver: $DRIVER"
echo "  - CPUs: $CPUS"
echo "  - Memory: $MEMORY MB"
echo "  - Disk: $DISK_SIZE"
echo "  - Kubernetes: $K8S_VERSION"
echo ""

minikube start \
  --driver=$DRIVER \
  --cpus=$CPUS \
  --memory=$MEMORY \
  --disk-size=$DISK_SIZE \
  --kubernetes-version=$K8S_VERSION

echo ""
echo "✅ Minikube cluster started successfully!"
echo ""

# Verify the cluster
echo "📊 Cluster Information:"
echo "===================="
kubectl cluster-info
echo ""

echo "🔍 Node Status:"
kubectl get nodes
echo ""

echo "🌐 Minikube IP: $(minikube ip)"
echo ""

# Enable useful addons
echo "📦 Enabling useful addons..."
minikube addons enable metrics-server
minikube addons enable ingress
echo ""

echo "✅ Setup complete!"
echo ""
echo "Next steps:"
echo "  Run: ./scripts/install-rancher.sh"
echo ""

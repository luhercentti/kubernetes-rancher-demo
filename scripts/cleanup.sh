#!/bin/bash

echo "🧹 Cleaning up Rancher Kubernetes Lab..."
echo "========================================"
echo ""

read -p "This will delete your Minikube cluster and all data. Continue? (y/n) " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "Cleanup cancelled."
    exit 1
fi

echo "🗑️  Deleting Minikube cluster..."
minikube delete

echo ""
echo "✅ Cleanup complete!"
echo ""
echo "To start over, run:"
echo "  ./scripts/start-minikube.sh"
echo "  ./scripts/install-rancher.sh"
echo ""

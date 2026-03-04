#!/bin/bash

echo "🌐 Setting up port-forward to Rancher..."
echo "========================================"
echo ""
echo "Rancher will be accessible at: https://localhost:8443"
echo "Press Ctrl+C to stop port-forwarding"
echo ""

kubectl -n cattle-system port-forward svc/rancher 8443:443

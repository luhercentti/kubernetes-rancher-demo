#!/bin/bash

set -e

echo "🐄 Installing Rancher on Kubernetes..."
echo "======================================"
echo ""

# Configuration
RANCHER_VERSION="2.9.2"
CERT_MANAGER_VERSION="v1.15.3"
RANCHER_NAMESPACE="cattle-system"
CERT_MANAGER_NAMESPACE="cert-manager"

# Get Minikube IP
MINIKUBE_IP=$(minikube ip)
RANCHER_HOSTNAME="${MINIKUBE_IP}.sslip.io"

echo "🔧 Configuration:"
echo "  - Rancher Version: $RANCHER_VERSION"
echo "  - Cert-Manager Version: $CERT_MANAGER_VERSION"
echo "  - Hostname: $RANCHER_HOSTNAME"
echo ""

# Install cert-manager
echo "📦 Installing cert-manager..."
kubectl create namespace $CERT_MANAGER_NAMESPACE || true

# Add the Jetstack Helm repository
helm repo add jetstack https://charts.jetstack.io
helm repo update

# Install cert-manager CRDs
kubectl apply -f https://github.com/cert-manager/cert-manager/releases/download/${CERT_MANAGER_VERSION}/cert-manager.crds.yaml

# Install cert-manager
helm upgrade --install cert-manager jetstack/cert-manager \
  --namespace $CERT_MANAGER_NAMESPACE \
  --version $CERT_MANAGER_VERSION \
  --wait

echo "✅ cert-manager installed"
echo ""

# Wait for cert-manager to be ready
echo "⏳ Waiting for cert-manager to be ready..."
kubectl wait --for=condition=ready pod -l app.kubernetes.io/instance=cert-manager -n $CERT_MANAGER_NAMESPACE --timeout=300s
echo ""

# Install Rancher
echo "📦 Installing Rancher..."
kubectl create namespace $RANCHER_NAMESPACE || true

# Add the Rancher Helm repository
helm repo add rancher-stable https://releases.rancher.com/server-charts/stable
helm repo update

# Install Rancher
helm upgrade --install rancher rancher-stable/rancher \
  --namespace $RANCHER_NAMESPACE \
  --set hostname=$RANCHER_HOSTNAME \
  --set replicas=1 \
  --set bootstrapPassword=admin \
  --version $RANCHER_VERSION \
  --wait

echo "✅ Rancher installed"
echo ""

# Wait for Rancher to be ready
echo "⏳ Waiting for Rancher to be ready (this may take 5-10 minutes)..."
kubectl -n $RANCHER_NAMESPACE rollout status deploy/rancher

echo ""
echo "================================================================"
echo "✅ Rancher installation complete!"
echo "================================================================"
echo ""
echo "🌐 Access Rancher at: https://$RANCHER_HOSTNAME"
echo ""
echo "📝 Default Credentials:"
echo "   Username: admin"
echo "   Password: admin"
echo ""
echo "⚠️  Note: You may see a security warning due to self-signed certificates."
echo "   This is expected for local development."
echo ""
echo "If the hostname doesn't work, use port-forward:"
echo "   kubectl -n cattle-system port-forward svc/rancher 8443:443"
echo "   Then access: https://localhost:8443"
echo ""
echo "🔍 To get the bootstrap password if needed:"
echo "   kubectl get secret --namespace cattle-system bootstrap-secret -o go-template='{{.data.bootstrapPassword|base64decode}}{{\"\\n\"}}'"
echo ""

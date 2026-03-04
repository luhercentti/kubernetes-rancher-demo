#!/bin/bash

set -e

echo "🚀 Installing dependencies for Rancher on Kubernetes (Apple Silicon)"
echo "=================================================================="
echo ""

# Check if running on macOS
if [[ "$OSTYPE" != "darwin"* ]]; then
    echo "❌ This script is designed for macOS"
    exit 1
fi

# Check if running on Apple Silicon
if [[ $(uname -m) != "arm64" ]]; then
    echo "⚠️  Warning: This script is optimized for Apple Silicon"
    read -p "Continue anyway? (y/n) " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        exit 1
    fi
fi

# Check for Homebrew
if ! command -v brew &> /dev/null; then
    echo "📦 Installing Homebrew..."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
else
    echo "✅ Homebrew already installed"
fi

# Install kubectl
if ! command -v kubectl &> /dev/null; then
    echo "📦 Installing kubectl..."
    brew install kubectl
else
    echo "✅ kubectl already installed ($(kubectl version --client --short 2>/dev/null || kubectl version --client))"
fi

# Install Minikube
if ! command -v minikube &> /dev/null; then
    echo "📦 Installing Minikube..."
    brew install minikube
else
    echo "✅ Minikube already installed ($(minikube version --short))"
fi

# Install Helm
if ! command -v helm &> /dev/null; then
    echo "📦 Installing Helm..."
    brew install helm
else
    echo "✅ Helm already installed ($(helm version --short))"
fi

# Check for Docker
if ! command -v docker &> /dev/null; then
    echo "⚠️  Docker is not installed"
    echo "Please install Docker Desktop for Mac (Apple Silicon) from:"
    echo "https://www.docker.com/products/docker-desktop/"
    echo ""
    echo "After installation, start Docker Desktop and run this script again."
    exit 1
else
    # Check if Docker is running
    if ! docker info &> /dev/null; then
        echo "⚠️  Docker is installed but not running"
        echo "Please start Docker Desktop and run this script again."
        exit 1
    fi
    echo "✅ Docker is installed and running"
fi

echo ""
echo "✅ All dependencies installed successfully!"
echo ""
echo "Next steps:"
echo "  1. Run: ./scripts/start-minikube.sh"
echo "  2. Run: ./scripts/install-rancher.sh"
echo ""

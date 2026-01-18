#!/usr/bin/env bash
set -euo pipefail

NAMESPACE="adaptive-env"
REQUIRED_TOOLS=(docker minikube kubectl terraform)

log() {
  echo ""
  echo "▶ $1"
}

success() {
  echo "✅ $1"
}

error() {
  echo "❌ $1"
  exit 1
}


echo "▶ Checking prerequisites..."

for tool in "${REQUIRED_TOOLS[@]}"; do
  if ! command -v "$tool" >/dev/null 2>&1; then
    echo "❌ $tool is not installed or not in PATH"
    exit 1
  fi
  echo "✔ $tool found"
done

echo "▶ Starting Minikube (Docker driver)..."
minikube start --driver=docker

echo "▶ Ensuring Minikube has at least 2 nodes..."
minikube node add

echo "▶ Waiting for Kubernetes API..."
kubectl wait --for=condition=Ready nodes --all --timeout=120s

log "Applying namespace"
kubectl apply -f k8s/namespace.yaml || error "Failed to apply namespace"

log "Applying config manifests"
kubectl apply -f k8s/config/ -n "$NAMESPACE" || error "Failed to apply config"

log "Applying infrastructure manifests"
kubectl apply -f k8s/infrastructure/ -n "$NAMESPACE" || error "Failed to apply infrastructure"

log "Applying services manifests"
kubectl apply -f k8s/services/ -n "$NAMESPACE" || error "Failed to apply services"

log "Applying monitoring manifests"
kubectl apply -f k8s/monitoring/ -n "$NAMESPACE" || error "Failed to apply monitoring"

log "Waiting for deployments to become ready"
kubectl get deployments -n "$NAMESPACE" --no-headers 2>/dev/null | while read -r name _; do
  kubectl rollout status deployment "$name" -n "$NAMESPACE" --timeout=120s
done

success "All manifests applied successfully"

echo "✅ Deployment complete"

log "Current pod status"
kubectl get pods -n "$NAMESPACE" -o wide

log "To access service you need to execute command: minikube service <SERVICE> -n adaptive-env:"

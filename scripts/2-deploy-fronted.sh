#!/bin/bash
# scripts/2-deploy-frontend.sh
# Deploy frontend application to Kubernetes

set -e

echo "Deploying frontend to Kubernetes"
echo ""

# Check if kubectl is configured
if ! kubectl cluster-info >/dev/null 2>&1; then
    echo "kubectl is not configured"
    echo "Run scripts/2-configure-kubectl.sh first"
    exit 1
fi

# Check if GitLab registry secret exists
if ! kubectl get secret gitlab-registry-secret -n platform >/dev/null 2>&1; then
    echo "GitLab registry secret not found in namespace 'platform'"
    echo "Run scripts/4-setup-gitlab-secret.sh first"
    exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
K8S_DIR="$SCRIPT_DIR/../kubernetes"

echo "Creating namespace"
kubectl apply -f "$K8S_DIR/namespaces/platform.yaml"

echo ""
echo "Deploying frontend deployment"
kubectl apply -f "$K8S_DIR/frontend/deployment.yaml"

echo ""
echo "Deploying frontend service"
kubectl apply -f "$K8S_DIR/frontend/service.yaml"

echo ""
echo "Creating ingress"
kubectl apply -f "$K8S_DIR/ingress/ingress-rules.yaml"

echo ""
echo "Waiting for frontend pods to be ready"
kubectl wait --for=condition=ready pod \
    -l app=frontend \
    -n platform \
    --timeout=300s

echo ""
echo "Frontend deployed successfully"
echo ""

echo "Deployment status"
kubectl get pods -n platform
echo ""
kubectl get svc -n platform
echo ""
kubectl get ingress -n platform
echo ""

# Optional: show ingress controller external IP if available
INGRESS_IP=$(kubectl get svc -n ingress-nginx ingress-nginx-controller \
    -o jsonpath='{.status.loadBalancer.ingress[0].ip}' 2>/dev/null || true)

if [ -n "$INGRESS_IP" ]; then
    echo ""
    echo "Ingress controller external IP:"
    echo "$INGRESS_IP"
else
    echo ""
    echo "Ingress controller external IP not assigned yet"
    echo "Check with: kubectl get svc -n ingress-nginx"
fi

echo ""
echo "Useful commands"
echo "kubectl logs -n platform -l app=frontend --tail=100"
echo "kubectl describe pod -n platform <pod-name>"
echo "kubectl exec -it -n platform <pod-name> -- /bin/sh"
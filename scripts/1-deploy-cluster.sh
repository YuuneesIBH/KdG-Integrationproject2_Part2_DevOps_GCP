#!/bin/bash
# scripts/1-deploy-cluster.sh
# Deploy GKE cluster using Terraform

set -e

echo "Deploying GKE Cluster"
echo ""

# Check if terraform is installed
if ! command -v terraform >/dev/null 2>&1; then
    echo "Terraform is not installed"
    echo "Install from: https://developer.hashicorp.com/terraform/downloads"
    exit 1
fi

# Check if gcloud is installed
if ! command -v gcloud >/dev/null 2>&1; then
    echo "gcloud CLI is not installed"
    echo "Install from: https://cloud.google.com/sdk/docs/install"
    exit 1
fi

# Move to terraform directory
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
TERRAFORM_DIR="$SCRIPT_DIR/../terraform"

cd "$TERRAFORM_DIR"

# Check terraform.tfvars
if [ ! -f "terraform.tfvars" ]; then
    echo "terraform.tfvars not found"
    echo "Copy terraform.tfvars.example to terraform.tfvars and fill in values"
    exit 1
fi

# Check GCP credentials
if [ ! -f "../gcp-key.json" ]; then
    echo "gcp-key.json not found in project root"
    echo "Run scripts/setup-gcloud.sh first"
    exit 1
fi

echo "Running terraform init"
terraform init

echo ""
echo "Running terraform plan"
terraform plan -out=tfplan

echo ""
read -p "Apply this plan? Type 'yes' to continue: " confirm

if [ "$confirm" != "yes" ]; then
    echo "Deployment cancelled"
    exit 1
fi

echo ""
echo "Applying terraform plan"
terraform apply tfplan

echo ""
echo "Cluster deployment completed successfully"
echo ""
echo "Next steps:"
echo "1. Run: scripts/2-configure-kubectl.sh"
echo "2. Run: scripts/3-install-nginx-ingress.sh"
echo "3. Run: scripts/4-deploy-frontend.sh"
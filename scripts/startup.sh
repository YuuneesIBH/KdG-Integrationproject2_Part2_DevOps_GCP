#!/bin/bash
set -e

PROJECT_ID="ip2-devops4-480317"
REGION="europe-west1"
ZONE="europe-west1-b"
SERVICE_ACCOUNT_NAME="terraform-sa"
SERVICE_ACCOUNT_EMAIL="${SERVICE_ACCOUNT_NAME}@${PROJECT_ID}.iam.gserviceaccount.com"
KEY_FILE="./gcp-key.json"

echo "Starting GCP Bootstrap..."

echo "Setting project..."
gcloud config set project $PROJECT_ID

echo "Enabling APIs..."
gcloud services enable compute.googleapis.com
gcloud services enable container.googleapis.com
gcloud services enable servicenetworking.googleapis.com

echo "Creating service account if needed..."
if ! gcloud iam service-accounts describe $SERVICE_ACCOUNT_EMAIL &>/dev/null; then
  gcloud iam service-accounts create $SERVICE_ACCOUNT_NAME \
    --display-name="Terraform Service Account"
fi

echo "Granting IAM roles..."
for role in roles/container.admin roles/compute.admin roles/iam.serviceAccountUser; do
  gcloud projects add-iam-policy-binding $PROJECT_ID \
    --member="serviceAccount:${SERVICE_ACCOUNT_EMAIL}" \
    --role="$role" \
    --quiet
done

echo "Creating service account key..."
if [ ! -f "$KEY_FILE" ]; then
  gcloud iam service-accounts keys create $KEY_FILE \
    --iam-account=$SERVICE_ACCOUNT_EMAIL
fi

echo "Setting defaults..."
gcloud config set compute/region $REGION
gcloud config set compute/zone $ZONE

echo "Bootstrap complete."
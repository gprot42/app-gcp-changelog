#!/bin/bash
# Cleanup all Cloud Run Job and Scheduler resources
set -e

# Configuration
PROJECT_ID=$(gcloud config get-value project)
REGION="us-central1"
JOB_NAME="changelog-job"
SCHEDULER_NAME="changelog-scheduler"
SERVICE_ACCOUNT_NAME="changelog-invoker"
SECRET_NAME="gmail-service-account"

echo "=================================="
echo "Changelog Job Cleanup"
echo "=================================="
echo ""
echo "Project ID: $PROJECT_ID"
echo "Region: $REGION"
echo ""
echo "This will delete:"
echo "  - Cloud Run Job: ${JOB_NAME}"
echo "  - Cloud Scheduler: ${SCHEDULER_NAME}"
echo "  - Service Account: ${SERVICE_ACCOUNT_NAME}"
echo "  - Secret: ${SECRET_NAME}"
echo ""
read -p "Are you sure? (y/N): " CONFIRM
if [ "$CONFIRM" != "y" ] && [ "$CONFIRM" != "Y" ]; then
  echo "Cancelled."
  exit 0
fi
echo ""

# Delete Cloud Scheduler job
echo "1. Deleting Cloud Scheduler job..."
if gcloud scheduler jobs describe ${SCHEDULER_NAME} --location=${REGION} --quiet 2>/dev/null; then
  gcloud scheduler jobs delete ${SCHEDULER_NAME} --location=${REGION} --quiet
  echo "✓ Scheduler job deleted"
else
  echo "Scheduler job not found, skipping"
fi
echo ""

# Delete Cloud Run Job
echo "2. Deleting Cloud Run Job..."
if gcloud run jobs describe ${JOB_NAME} --region=${REGION} --quiet 2>/dev/null; then
  gcloud run jobs delete ${JOB_NAME} --region=${REGION} --quiet
  echo "✓ Cloud Run Job deleted"
else
  echo "Cloud Run Job not found, skipping"
fi
echo ""

# Delete Secret
echo "3. Deleting Secret..."
if gcloud secrets describe ${SECRET_NAME} --quiet 2>/dev/null; then
  gcloud secrets delete ${SECRET_NAME} --quiet
  echo "✓ Secret deleted"
else
  echo "Secret not found, skipping"
fi
echo ""

# Delete Service Account
echo "4. Deleting Service Account..."
if gcloud iam service-accounts describe ${SERVICE_ACCOUNT_NAME}@${PROJECT_ID}.iam.gserviceaccount.com --quiet 2>/dev/null; then
  gcloud iam service-accounts delete ${SERVICE_ACCOUNT_NAME}@${PROJECT_ID}.iam.gserviceaccount.com --quiet
  echo "✓ Service account deleted"
else
  echo "Service account not found, skipping"
fi
echo ""

echo "=================================="
echo "Cleanup Complete!"
echo "=================================="

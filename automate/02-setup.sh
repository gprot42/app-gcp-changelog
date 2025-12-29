#!/bin/bash
# Setup Cloud Run Job with Cloud Scheduler (7 AM Zurich time daily)
set -e

# Configuration
PROJECT_ID=$(gcloud config get-value project)
REGION="us-central1"
JOB_NAME="changelog-job"
SCHEDULER_NAME="changelog-scheduler"
SERVICE_ACCOUNT_NAME="changelog-invoker"

echo "=================================="
echo "Changelog Job Scheduler Setup"
echo "=================================="
echo ""

# Prompt for email addresses
read -p "Enter FROM email address: " FROM_EMAIL
read -p "Enter TO email address: " TO_EMAIL

if [ -z "$FROM_EMAIL" ] || [ -z "$TO_EMAIL" ]; then
  echo "Error: Both FROM and TO email addresses are required."
  exit 1
fi

echo ""
echo "Project ID: $PROJECT_ID"
echo "Region: $REGION"
echo "From: $FROM_EMAIL"
echo "To: $TO_EMAIL"
echo ""

# Enable required APIs
echo "1. Enabling required APIs..."
gcloud services enable \
  cloudscheduler.googleapis.com \
  run.googleapis.com \
  cloudbuild.googleapis.com \
  secretmanager.googleapis.com \
  --quiet

echo "✓ APIs enabled"
echo ""

# Create service account for Cloud Scheduler
echo "2. Creating service account for Cloud Scheduler..."
if gcloud iam service-accounts describe ${SERVICE_ACCOUNT_NAME}@${PROJECT_ID}.iam.gserviceaccount.com --quiet 2>/dev/null; then
  echo "Service account already exists, skipping creation"
else
  gcloud iam service-accounts create ${SERVICE_ACCOUNT_NAME} \
    --display-name="Changelog Scheduler Invoker" \
    --quiet
  echo "✓ Service account created"
fi
echo ""

# Grant the service account permission to invoke Cloud Run
echo "3. Setting up IAM permissions..."
gcloud projects add-iam-policy-binding ${PROJECT_ID} \
  --member="serviceAccount:${SERVICE_ACCOUNT_NAME}@${PROJECT_ID}.iam.gserviceaccount.com" \
  --role="roles/run.invoker" \
  --quiet

echo "✓ IAM permissions configured"
echo ""

# Upload service account JSON to Secret Manager
echo "4. Uploading Gmail service account to Secret Manager..."
SECRET_NAME="gmail-service-account"

# Get project number for the compute service account
PROJECT_NUMBER=$(gcloud projects describe ${PROJECT_ID} --format='value(projectNumber)')

if gcloud secrets describe ${SECRET_NAME} --quiet 2>/dev/null; then
  echo "Secret already exists, updating..."
  gcloud secrets versions add ${SECRET_NAME} --data-file=gmail_service_account.json --quiet
else
  gcloud secrets create ${SECRET_NAME} --data-file=gmail_service_account.json --quiet
fi

# Grant the Cloud Run service account access to the secret
gcloud secrets add-iam-policy-binding ${SECRET_NAME} \
  --member="serviceAccount:${PROJECT_NUMBER}-compute@developer.gserviceaccount.com" \
  --role="roles/secretmanager.secretAccessor" \
  --quiet

echo "✓ Secret uploaded"
echo ""

# Deploy the Cloud Run Job
echo "5. Deploying Cloud Run Job..."

gcloud run jobs deploy ${JOB_NAME} \
  --image=gcr.io/${PROJECT_ID}/changelog-app:latest \
  --region=${REGION} \
  --set-env-vars="FROMEMAIL=${FROM_EMAIL},TOEMAIL=${TO_EMAIL}" \
  --set-secrets="/secrets/gmail_service_account.json=${SECRET_NAME}:latest" \
  --quiet

echo "✓ Cloud Run Job deployed"

# Create Cloud Scheduler job (7 AM Zurich time = Europe/Zurich timezone)
echo "6. Creating Cloud Scheduler job (7 AM Zurich time daily)..."
if gcloud scheduler jobs describe ${SCHEDULER_NAME} --location=${REGION} --quiet 2>/dev/null; then
  echo "Scheduler job already exists, deleting and recreating..."
  gcloud scheduler jobs delete ${SCHEDULER_NAME} --location=${REGION} --quiet
fi

# Create scheduler to trigger Cloud Run Job
gcloud scheduler jobs create http ${SCHEDULER_NAME} \
  --location=${REGION} \
  --schedule="0 7 * * *" \
  --time-zone="Europe/Zurich" \
  --uri="https://${REGION}-run.googleapis.com/apis/run.googleapis.com/v1/namespaces/${PROJECT_ID}/jobs/${JOB_NAME}:run" \
  --http-method=POST \
  --oauth-service-account-email="${SERVICE_ACCOUNT_NAME}@${PROJECT_ID}.iam.gserviceaccount.com" \
  --quiet

echo "✓ Cloud Scheduler job created (7 AM Zurich time daily)"
echo ""

echo "=================================="
echo "Setup Complete!"
echo "=================================="
echo ""
echo "The job will run automatically at 7 AM Zurich time every day."
echo ""
echo "To test manually:"
echo "  gcloud run jobs execute ${JOB_NAME} --region=${REGION}"
echo ""
echo "To trigger the scheduler immediately:"
echo "  gcloud scheduler jobs run ${SCHEDULER_NAME} --location=${REGION}"
echo ""
echo "To view logs:"
echo "  gcloud run jobs logs ${JOB_NAME} --region=${REGION}"

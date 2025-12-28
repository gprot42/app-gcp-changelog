# Automate

Cloud Run Job for automated changelog emails with Cloud Scheduler.

## Prerequisites

1. **Gmail Service Account**: The SMTP proxy requires a Google Workspace service account with domain-wide delegation. Follow the setup instructions at:
   
   👉 https://github.com/gprot42/workspace-gmail-sender

2. **Create `gmail_service_account.json`**: After setting up the service account, download the JSON key file and save it as `gmail_service_account.json` in this folder.

## Files

- `01-gcloud-builds.sh` - Build container image
- `02-setup.sh` - Setup Cloud Run Job and Scheduler
- `99-cleanup.sh` - Remove all deployed resources
- `showme-myupdates.sh` - Main script that sends changelog emails
- `smtp_proxy.py` - SMTP to Gmail API proxy (embedded in container)
- `Dockerfile` - Container image (includes both app and smtp proxy)
- `gmail_service_account.json` - Service account key (not in git)

## Deploy

### Step 1: Build and push image
```bash
cd automate
./01-gcloud-builds.sh
```

### Step 2: Setup job and scheduler
```bash
./02-setup.sh
```

This will prompt for email addresses, then:
- Deploy Cloud Run Job
- Create Cloud Scheduler to run at **7 AM Zurich time** daily

### Step 3: Test manually
```bash
gcloud run jobs execute changelog-job --region=us-central1
```

## Local Run

```bash
# Start SMTP proxy (terminal 1)
python smtp_proxy.py

# Run script (terminal 2)
./showme-myupdates.sh
```


FROM python:3.11-slim

# Install system dependencies
RUN apt-get update && apt-get install -y \
    swaks \
    curl \
    bash \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# Copy requirements and install Python dependencies
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Install SMTP proxy dependencies
RUN pip install --no-cache-dir \
    aiosmtpd \
    google-auth \
    google-auth-oauthlib \
    google-api-python-client

# Copy application files
COPY changelog.py .
COPY automate/showme-myupdates.sh .
COPY automate/smtp_proxy.py .
COPY automate/start.sh .
# Note: gmail_service_account.json should be mounted as a secret at runtime

# Make scripts executable
RUN chmod +x changelog.py showme-myupdates.sh start.sh

# Use bash explicitly
CMD ["bash", "/app/start.sh"]


#!/bin/bash
# Start SMTP proxy in background
python /app/smtp_proxy.py &
sleep 2
# Run the main changelog script
cd /app && ./showme-myupdates.sh

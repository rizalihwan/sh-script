#!/bin/bash

# Define variables
THRESHOLD=80 # Percentage threshold for disk usage
PARTITION="/" # The partition to monitor (root partition in this case)
EMAIL="rizalihwan94@gmail.com" # Email address for alerts

# Get current disk usage
USAGE=$(df -h "$PARTITION" | grep "$PARTITION" | awk '{print $5}' | sed 's/%//g')

# Check if usage exceeds threshold
if [ "$USAGE" -gt "$THRESHOLD" ]; then
  SUBJECT="Disk Usage Alert on $(hostname)"
  MESSAGE="Disk usage on $PARTITION is currently ${USAGE}% which exceeds the threshold of ${THRESHOLD}%."
  echo "$MESSAGE" | mail -s "$SUBJECT" "$EMAIL"
  echo "Alert email sent to $EMAIL."
else
  echo "Disk usage on $PARTITION is ${USAGE}%, which is within the acceptable limit."
fi
#!/bin/bash

# Application HTTP Health Checker

URL="${1:-http://localhost:4499}"

echo "=================================="
echo "    APPLICATION HEALTH CHECK"
echo "=================================="

echo ""
echo "Application URL: $URL"
echo "Check Time: $(date)"

HTTP_STATUS=$(curl -s -o /dev/null -w "%{http_code}" --max-time 10 "$URL")

echo ""
echo "HTTP Status Code: $HTTP_STATUS"

if [[ "$HTTP_STATUS" =~ ^[23][0-9][0-9]$ ]]; then
    echo "Application Status: HEALTHY"
    exit 0
else
    echo "Application Status: UNHEALTHY"
    exit 1
fi

#!/bin/bash

TARGET_URL="http://todolist-api:8080"

echo "1. Testing connectivity to todolist-api..."
docker exec zaproxy curl -I $TARGET_URL

if [ $? -eq 0 ]; then
    echo "✅ Connectivity OK"
else
    echo "❌ Cannot reach todolist-api"
    exit 1
fi

echo "2. Starting spider scan..."
curl "http://localhost:8080/JSON/spider/action/scan/?url=$TARGET_URL"

echo "3. Monitoring spider progress..."
while true; do
    status=$(curl -s "http://localhost:8080/JSON/spider/view/status/" | jq -r '.status')
    echo "Spider progress: $status%"
    if [[ "$status" == "100" ]]; then
        break
    fi
    sleep 5
done

echo "4. URLs discovered:"
curl -s "http://localhost:8080/JSON/core/view/urls/" | jq -r '.urls[]'

echo "5. Starting active security scan..."
curl "http://localhost:8080/JSON/ascan/action/scan/?url=$TARGET_URL"

echo "6. Monitoring active scan progress..."
while true; do
    status=$(curl -s "http://localhost:8080/JSON/ascan/view/status/" | jq -r '.status')
    echo "Active scan progress: $status%"
    if [[ "$status" == "100" ]]; then
        break
    fi
    sleep 10
done

echo "7. 🔍 Security Scan Results:"
echo "================================"
curl -s "http://localhost:8080/JSON/core/view/alerts/" | jq '.alerts[] | {
    vulnerability: .name,
    risk_level: .risk,
    confidence: .confidence,
    url: .url,
    description: .description
}'

echo "8. 📊 Summary:"
high_risk=$(curl -s "http://localhost:8080/JSON/core/view/alerts/" | jq '[.alerts[] | select(.risk == "High")] | length')
medium_risk=$(curl -s "http://localhost:8080/JSON/core/view/alerts/" | jq '[.alerts[] | select(.risk == "Medium")] | length')
low_risk=$(curl -s "http://localhost:8080/JSON/core/view/alerts/" | jq '[.alerts[] | select(.risk == "Low")] | length')

echo "High Risk: $high_risk"
echo "Medium Risk: $medium_risk" 
echo "Low Risk: $low_risk"
#!/bin/bash
cd /workspaces/alhabasha-bot
echo "1/4 Starting Chatwoot..."
docker compose up -d
echo "2/4 Checking tools..."
command -v pm2 >/dev/null || npm install -g pm2
command -v n8n >/dev/null || npm install -g n8n
echo "3/4 Starting n8n in the background..."
URL="https://${CODESPACE_NAME}-5678.app.github.dev"
pm2 delete n8n >/dev/null 2>&1
N8N_PUSH_BACKEND=sse N8N_PROXY_HOPS=1 N8N_EDITOR_BASE_URL=$URL WEBHOOK_URL=$URL pm2 start n8n --name n8n
echo "4/4 Making ports public..."
gh codespace ports visibility 3000:public 5678:public -c "$CODESPACE_NAME" 2>/dev/null || echo "-> Set 3000 and 5678 to Public in the Ports tab"
for i in $(seq 1 30); do curl -s -o /dev/null http://127.0.0.1:3000 && break; sleep 5; done
echo ""
echo "Chatwoot: https://${CODESPACE_NAME}-3000.app.github.dev"
echo "n8n:      $URL"

#!/bin/bash
set -e

# ===== CONFIG =====
RG="tema2-andra-criveanu-505-group"
LOCATION="francecentral"

APP_NAME="tema2-andra-criveanu-505"
PLAN_NAME="asp-tema2-andra-criveanu-505"

SQL_SERVER="tema2sql505"
SQL_DB="tema2db"
SQL_ADMIN="sqladmin"
SQL_PASSWORD="PAROLA_TA_SQL_REALA"

# ===== CREATE RESOURCE GROUP =====
az group create \
  --name $RG \
  --location $LOCATION

# ===== CREATE APP SERVICE PLAN =====
az appservice plan create \
  --name $PLAN_NAME \
  --resource-group $RG \
  --sku B1 \
  --is-linux

# ===== CREATE WEB APP =====
az webapp create \
  --resource-group $RG \
  --plan $PLAN_NAME \
  --name $APP_NAME \
  --runtime "NODE|20-lts"

# ===== CREATE SQL SERVER =====
az sql server create \
  --name $SQL_SERVER \
  --resource-group $RG \
  --location $LOCATION \
  --admin-user $SQL_ADMIN \
  --admin-password $SQL_PASSWORD

# ===== CREATE SQL DATABASE =====
az sql db create \
  --resource-group $RG \
  --server $SQL_SERVER \
  --name $SQL_DB \
  --service-objective Basic

# ===== BLOCK ALL PUBLIC ACCESS =====
az sql server firewall-rule delete \
  --resource-group $RG \
  --server $SQL_SERVER \
  --name AllowAllAzureIPs || true

# ===== ALLOW APP SERVICE OUTBOUND IPs =====
OUTBOUND_IPS=$(az webapp show \
  --name $APP_NAME \
  --resource-group $RG \
  --query outboundIpAddresses \
  -o tsv)

IFS=',' read -ra IPS <<< "$OUTBOUND_IPS"

i=0
for ip in "${IPS[@]}"; do
  az sql server firewall-rule create \
    --resource-group $RG \
    --server $SQL_SERVER \
    --name "app-ip-$i" \
    --start-ip-address $ip \
    --end-ip-address $ip
  i=$((i+1))
done

# ===== SET CONNECTION STRING =====
CONN_STRING="Server=tcp:${SQL_SERVER}.database.windows.net,1433;Database=${SQL_DB};User ID=${SQL_ADMIN};Password=${SQL_PASSWORD};Encrypt=true;TrustServerCertificate=false;"

az webapp config appsettings set \
  --resource-group $RG \
  --name $APP_NAME \
  --settings DB_CONNECTION_STRING="$CONN_STRING"

# ===== DEPLOY APP =====
zip -r app.zip . -x "*.git*"

az webapp deploy \
  --resource-group $RG \
  --name $APP_NAME \
  --src-path app.zip \
  --type zip

echo "DEPLOY COMPLETED"

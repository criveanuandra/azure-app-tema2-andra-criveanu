# Azure App Service – Tema 2

## 1. Full name
Andra Maria Criveanu

## 2. Public URL of the deployed web app
https://tema2-andra-criveanu-505-cpcpdpnbef8hfcn.francecentral-01.azurewebsites.net

## 3. Technology stack used
- Backend: Node.js (Express)
- Frontend: HTML, CSS, JavaScript
- Hosting: Azure App Service (Linux)
- Deployment: Azure CLI + ZIP deploy

## 4. Database choice
Azure SQL Database

## 5. Security explanation

### a. How database access was restricted
Public access to the Azure SQL Database server was restricted using firewall rules.
The option **“Allow Azure services and resources to access this server”** is disabled.

Only explicitly allowed IP addresses can connect to the database.

### b. Which IPs were allowed
Only the outbound IP addresses of the Azure App Service were added as firewall rules.
No other public IP addresses are allowed to access the database.

This ensures that only the deployed App Service can connect to the database.

## 6. Instructions to test the app
1. Open the public URL in a browser.
2. Enter text in the input field.
3. Click the “Enter” button.
4. The item is stored in the database and displayed in the list below.
5. Refresh the page to verify that the list is persisted.

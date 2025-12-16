# Quick Reference Guide

## Installation

```bash
chmod +x install.sh && ./install.sh
```

## Starting Services

### Terminal 1 - Backend
```bash
chmod +x start-fineract.sh && ./start-fineract.sh
```

### Terminal 2 - Frontend
```bash
chmod +x start-community-app.sh && ./start-community-app.sh
```

## Access Points

- **Web UI**: http://localhost:9000
- **API**: http://localhost:8080/fineract-provider/api/v1
- **API Docs**: http://localhost:8080/fineract-provider/swagger-ui/index.html

## Default Credentials

- **Username**: mifos
- **Password**: password

## Common Commands

### Check MySQL Status
```bash
sudo service mysql status
sudo service mysql start
```

### Test API
```bash
curl -u mifos:password http://localhost:8080/fineract-provider/api/v1/offices
```

### View Logs
```bash
# Fineract logs
cd /workspaces/bank-cms/fineract
./gradlew bootRun --info

# Community App logs are in the terminal
```

### Rebuild Fineract
```bash
cd /workspaces/bank-cms/fineract
./gradlew clean build -x test
```

### Database Access
```bash
mysql -u mifos -ppassword fineract_tenants
```

## Stopping Services

Press `Ctrl+C` in each terminal running the services.

## Cleanup

```bash
# Stop services
# Press Ctrl+C in both terminals

# Stop MySQL
sudo service mysql stop

# Remove installations (optional)
rm -rf /workspaces/bank-cms/fineract
rm -rf /workspaces/bank-cms/community-app
```

## Directory Structure

```
/workspaces/bank-cms/
├── README.md                 # Full documentation
├── QUICK_START.md           # This file
├── install.sh               # Installation script
├── start-fineract.sh        # Start backend
├── start-community-app.sh   # Start frontend
├── manage-db.sh            # Database utilities
├── fineract/               # Backend code
└── community-app/          # Frontend code
```

## Ports Used

- **8080**: Fineract Backend API
- **9000**: Community App Frontend
- **3306**: MySQL Database

## Troubleshooting Quick Fixes

### Port already in use
```bash
sudo lsof -i :8080  # or :9000
sudo kill -9 <PID>
```

### MySQL won't start
```bash
sudo service mysql stop
sudo service mysql start
```

### Can't login to Community App
- Ensure Fineract backend is fully started (check for "Started FineractApplication" message)
- Check API is responding: `curl http://localhost:8080/fineract-provider/api/v1/offices`
- Clear browser cache and try again

### Build errors
```bash
cd /workspaces/bank-cms/fineract
./gradlew clean
./gradlew build -x test -x integrationTest
```

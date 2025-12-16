# Apache Fineract + Mifos X Community App Installation

This repository contains scripts to install and run Apache Fineract (backend) with Mifos X Community App (UI) using MySQL on Linux without Docker.

## Overview

- **Apache Fineract**: Open-source core banking platform
- **Mifos X Community App**: Web-based UI for Fineract
- **MySQL**: Database backend
- **No Docker**: Native Linux installation

## Prerequisites

- Ubuntu/Debian-based Linux system
- Java 17+ (OpenJDK 25 is installed in this environment)
- Git
- Sudo access for installing packages

## Quick Start

### 1. Run the Installation Script

```bash
chmod +x install.sh
./install.sh
```

This script will:
- Install MySQL Server
- Install Node.js and npm
- Clone Apache Fineract repository
- Clone Mifos X Community App repository
- Configure MySQL databases
- Build both applications
- Set up configurations

**Note:** The build process may take 10-15 minutes depending on your system.

### 2. Start the Backend (Fineract)

In your first terminal:

```bash
chmod +x start-fineract.sh
./start-fineract.sh
```

Wait for the message: "Started FineractApplication" - this indicates the backend is ready.

### 3. Start the Frontend (Community App)

In a second terminal:

```bash
chmod +x start-community-app.sh
./start-community-app.sh
```

### 4. Access the Application

Open your browser and navigate to:
```
http://localhost:9000
```

**Default Login Credentials:**
- Username: `mifos`
- Password: `password`

## Manual Installation Steps

If you prefer to run commands manually instead of using the install script:

### Step 1: Install Prerequisites

```bash
# Update system
sudo apt-get update

# Install MySQL
sudo apt-get install -y mysql-server

# Install Node.js 18.x
curl -fsSL https://deb.nodesource.com/setup_18.x | sudo -E bash -
sudo apt-get install -y nodejs

# Install build tools
sudo apt-get install -y build-essential git maven
```

### Step 2: Configure MySQL

```bash
# Start MySQL service
sudo service mysql start

# Connect to MySQL as root
sudo mysql -u root

# Run these SQL commands:
```

```sql
CREATE USER IF NOT EXISTS 'mifos'@'localhost' IDENTIFIED BY 'password';
CREATE USER IF NOT EXISTS 'mifos'@'%' IDENTIFIED BY 'password';

CREATE DATABASE IF NOT EXISTS `fineract_tenants`;
CREATE DATABASE IF NOT EXISTS `fineract_default`;

GRANT ALL PRIVILEGES ON `fineract_tenants`.* TO 'mifos'@'localhost';
GRANT ALL PRIVILEGES ON `fineract_default`.* TO 'mifos'@'localhost';
GRANT ALL PRIVILEGES ON `fineract_tenants`.* TO 'mifos'@'%';
GRANT ALL PRIVILEGES ON `fineract_default`.* TO 'mifos'@'%';

FLUSH PRIVILEGES;
EXIT;
```

### Step 3: Clone and Build Fineract

```bash
# Clone repository
git clone https://github.com/apache/fineract.git
cd fineract

# Build (this takes 10-15 minutes)
./gradlew clean bootJar -x test -x integrationTest
```

### Step 4: Clone and Setup Community App

```bash
cd /workspaces/bank-cms

# Clone repository
git clone https://github.com/openMF/community-app.git
cd community-app

# Install dependencies
npm install
```

### Step 5: Start Services

**Terminal 1 - Fineract Backend:**
```bash
cd /workspaces/bank-cms/fineract
sudo service mysql start
./gradlew bootRun
```

**Terminal 2 - Community App:**
```bash
cd /workspaces/bank-cms/community-app
npm start
```

## Configuration

### Fineract Configuration

The main configuration file is located at:
```
fineract/fineract-provider/src/main/resources/application-dev.properties
```

Key settings:
- **Database Host**: localhost:3306
- **Database User**: mifos
- **Database Password**: password
- **Server Port**: 8080
- **Context Path**: /fineract-provider

### Community App Configuration

Configuration file:
```
community-app/app/scripts/config.js
```

Default settings:
- **API URL**: http://localhost:8080
- **API Path**: /fineract-provider/api/v1
- **Dev Server Port**: 9000

## Useful Scripts

### Database Management

```bash
chmod +x manage-db.sh
./manage-db.sh
```

Options:
1. Show databases
2. Check Fineract tenant database
3. Check Fineract default database
4. Reset databases
5. Backup databases

### Manual Database Backup

```bash
# Create backup directory
mkdir -p /workspaces/bank-cms/backups

# Backup databases
mysqldump -u mifos -ppassword fineract_tenants > backups/fineract_tenants_backup.sql
mysqldump -u mifos -ppassword fineract_default > backups/fineract_default_backup.sql
```

## API Documentation

Once Fineract is running, access the API documentation at:
```
http://localhost:8080/fineract-provider/swagger-ui/index.html
```

Or the legacy API docs:
```
http://localhost:8080/fineract-provider/api-docs
```

## Troubleshooting

### MySQL Connection Issues

```bash
# Check if MySQL is running
sudo service mysql status

# Start MySQL if not running
sudo service mysql start

# Test connection
mysql -u mifos -ppassword -e "SELECT 1;"
```

### Port Already in Use

If port 8080 or 9000 is already in use:

```bash
# Find process using port 8080
sudo lsof -i :8080

# Kill the process
sudo kill -9 <PID>

# Or change the port in configuration files
```

### Build Failures

```bash
# Clean and rebuild Fineract
cd /workspaces/bank-cms/fineract
./gradlew clean
./gradlew build -x test
```

### Node/npm Issues

```bash
# Clear npm cache
npm cache clean --force

# Remove node_modules and reinstall
cd /workspaces/bank-cms/community-app
rm -rf node_modules
npm install
```

## Default Credentials

### Application Login
- **Username**: mifos
- **Password**: password

### MySQL Database
- **User**: mifos
- **Password**: password
- **Root**: (no password by default)

### Additional Test Users

After initial setup, you can create additional users through the Community App UI:
1. Login as mifos
2. Navigate to Admin → Users
3. Create new users with appropriate roles

## Architecture

```
┌─────────────────────────────────────┐
│   Browser (http://localhost:9000)  │
│     Mifos X Community App (UI)     │
└──────────────┬──────────────────────┘
               │
               │ HTTP/REST API
               │
┌──────────────▼──────────────────────┐
│  http://localhost:8080              │
│  Apache Fineract (Backend)          │
└──────────────┬──────────────────────┘
               │
               │ JDBC
               │
┌──────────────▼──────────────────────┐
│  MySQL Database (localhost:3306)    │
│  - fineract_tenants                 │
│  - fineract_default                 │
└─────────────────────────────────────┘
```

## Key Directories

```
/workspaces/bank-cms/
├── install.sh              # Main installation script
├── start-fineract.sh      # Start Fineract backend
├── start-community-app.sh # Start Community App UI
├── manage-db.sh           # Database management utilities
├── fineract/              # Apache Fineract source code
│   └── fineract-provider/
│       └── src/main/resources/
│           └── application-dev.properties
└── community-app/         # Mifos X Community App source
    └── app/scripts/
        └── config.js
```

## Development

### Fineract API Testing

```bash
# Test API endpoint
curl -u mifos:password http://localhost:8080/fineract-provider/api/v1/offices

# Get tenant list
curl -u mifos:password http://localhost:8080/fineract-provider/api/v1/tenants
```

### Rebuilding After Changes

**Fineract:**
```bash
cd /workspaces/bank-cms/fineract
./gradlew build -x test
# Restart the application
```

**Community App:**
```bash
cd /workspaces/bank-cms/community-app
# Changes are auto-reloaded in dev mode
```

## Production Considerations

For production deployment:

1. **Change Default Passwords**: Update all default credentials
2. **Use HTTPS**: Configure SSL/TLS certificates
3. **Database Security**: Implement proper database security
4. **Build for Production**: Use production builds instead of development servers
5. **Resource Limits**: Configure appropriate memory and connection pools
6. **Monitoring**: Set up logging and monitoring
7. **Backups**: Implement automated database backup strategy

## Resources

- [Apache Fineract Documentation](https://fineract.apache.org/)
- [Fineract GitHub](https://github.com/apache/fineract)
- [Mifos Community App GitHub](https://github.com/openMF/community-app)
- [Mifos Initiative](https://mifos.org/)

## License

- Apache Fineract: Apache License 2.0
- Mifos X Community App: Mozilla Public License 2.0

## Support

For issues and questions:
- [Fineract Mailing List](https://lists.apache.org/list.html?dev@fineract.apache.org)
- [Mifos Community Slack](https://mifos.slack.com/)
- [Stack Overflow - apache-fineract tag](https://stackoverflow.com/questions/tagged/apache-fineract)
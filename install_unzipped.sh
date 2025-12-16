#!/bin/bash

set -e

echo "================================================"
echo "Apache Fineract + Mifos X Installation Script"
echo "================================================"
echo ""

# Color codes for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Configuration
FINERACT_DIR="/workspaces/bank-cms/fineract"
COMMUNITY_APP_DIR="/workspaces/bank-cms/community-app"
MYSQL_USER="root"
MYSQL_PASSWORD="mysql"
FINERACT_DB="fineract_tenants"
FINERACT_DB_USER="mifos"
FINERACT_DB_PASSWORD="password"

echo "Step 1: Installing Prerequisites..."
echo "======================================"

# Update package list
sudo apt-get update

# Install MySQL Server
if ! command -v mysql &> /dev/null; then
    echo -e "${YELLOW}Installing MySQL Server...${NC}"
    sudo apt-get install -y mysql-server
else
    echo -e "${GREEN}MySQL already installed${NC}"
fi

# Install Node.js and npm (required for Community App)
if ! command -v node &> /dev/null; then
    echo -e "${YELLOW}Installing Node.js and npm...${NC}"
    curl -fsSL https://deb.nodesource.com/setup_18.x | sudo -E bash -
    sudo apt-get install -y nodejs
else
    echo -e "${GREEN}Node.js already installed: $(node --version)${NC}"
fi

# Install build tools
echo -e "${YELLOW}Installing build tools...${NC}"
sudo apt-get install -y build-essential git maven

echo ""
echo "Step 2: Configuring MySQL..."
echo "======================================"

# Start MySQL service
sudo service mysql start

# Secure MySQL and create databases
echo -e "${YELLOW}Setting up MySQL databases...${NC}"

# Create SQL setup script
cat > /tmp/fineract_setup.sql << EOF
-- Create Fineract user
CREATE USER IF NOT EXISTS '${FINERACT_DB_USER}'@'localhost' IDENTIFIED BY '${FINERACT_DB_PASSWORD}';
CREATE USER IF NOT EXISTS '${FINERACT_DB_USER}'@'%' IDENTIFIED BY '${FINERACT_DB_PASSWORD}';

-- Create databases
CREATE DATABASE IF NOT EXISTS \`fineract_tenants\`;
CREATE DATABASE IF NOT EXISTS \`fineract_default\`;

-- Grant privileges
GRANT ALL PRIVILEGES ON \`fineract_tenants\`.* TO '${FINERACT_DB_USER}'@'localhost';
GRANT ALL PRIVILEGES ON \`fineract_default\`.* TO '${FINERACT_DB_USER}'@'localhost';
GRANT ALL PRIVILEGES ON \`fineract_tenants\`.* TO '${FINERACT_DB_USER}'@'%';
GRANT ALL PRIVILEGES ON \`fineract_default\`.* TO '${FINERACT_DB_USER}'@'%';

FLUSH PRIVILEGES;
EOF

# Execute SQL setup
sudo mysql -u root < /tmp/fineract_setup.sql

echo -e "${GREEN}MySQL databases configured successfully${NC}"

echo ""
echo "Step 3: Cloning Apache Fineract..."
echo "======================================"

if [ -d "$FINERACT_DIR" ]; then
    echo -e "${YELLOW}Fineract directory exists, pulling latest changes...${NC}"
    cd "$FINERACT_DIR"
    git pull
else
    echo -e "${YELLOW}Cloning Apache Fineract repository...${NC}"
    git clone https://github.com/apache/fineract.git "$FINERACT_DIR"
    cd "$FINERACT_DIR"
fi

echo ""
echo "Step 4: Configuring Java for Fineract..."
echo "======================================"

# Install and configure Java 17 (required for Fineract)
echo -e "${YELLOW}Installing Java 17...${NC}"
sudo apt-get install -y openjdk-17-jdk

# Set Java 17 for this build
export JAVA_HOME=/usr/lib/jvm/java-17-openjdk-amd64
export PATH=$JAVA_HOME/bin:$PATH

echo "Using Java version:"
java -version

echo ""
echo "Step 5: Building Apache Fineract..."
echo "======================================"

cd "$FINERACT_DIR"

# Create database configuration
mkdir -p "$FINERACT_DIR/fineract-provider/src/main/resources"

cat > "$FINERACT_DIR/fineract-provider/src/main/resources/application-dev.properties" << EOF
# MySQL Configuration
fineract.datasource.host=localhost
fineract.datasource.port=3306
fineract.datasource.username=${FINERACT_DB_USER}
fineract.datasource.password=${FINERACT_DB_PASSWORD}
fineract.datasource.tenant.driver=org.mariadb.jdbc.Driver
fineract.datasource.tenant.url=jdbc:mysql://localhost:3306/fineract_tenants
fineract.datasource.tenant.username=${FINERACT_DB_USER}
fineract.datasource.tenant.password=${FINERACT_DB_PASSWORD}
fineract.datasource.tenant.hikari.minimum-idle=3
fineract.datasource.tenant.hikari.maximum-pool-size=10

# Server Configuration
server.port=8080
server.servlet.context-path=/fineract-provider
EOF

echo -e "${YELLOW}Building Fineract (this may take 10-15 minutes)...${NC}"
./gradlew clean bootJar -x test

echo -e "${GREEN}Fineract built successfully${NC}"

echo ""
echo "Step 6: Cloning Mifos X Community App..."
echo "======================================"

if [ -d "$COMMUNITY_APP_DIR" ]; then
    echo -e "${YELLOW}Community App directory exists, pulling latest changes...${NC}"
    cd "$COMMUNITY_APP_DIR"
    git pull
else
    echo -e "${YELLOW}Cloning Mifos X Community App repository...${NC}"
    git clone https://github.com/openMF/community-app.git "$COMMUNITY_APP_DIR"
    cd "$COMMUNITY_APP_DIR"
fi

echo ""
echo "Step 7: Installing Community App Dependencies..."
echo "======================================"

cd "$COMMUNITY_APP_DIR"
npm install

echo ""
echo "Step 8: Configuring Community App..."
echo "======================================"

# Create configuration file
cat > "$COMMUNITY_APP_DIR/app/scripts/config.js" << EOF
angular.module('angularjsApp').constant('API_VERSION', '/fineract-provider/api/v1');
angular.module('angularjsApp').constant('FINERACT_PLATFORM_URL', 'http://localhost:8080');
EOF

echo -e "${GREEN}Community App configured successfully${NC}"

echo ""
echo "================================================"
echo -e "${GREEN}Installation Complete!${NC}"
echo "================================================"
echo ""
echo "To start the services:"
echo ""
echo "1. Start Fineract Backend:"
echo "   cd $FINERACT_DIR"
echo "   ./gradlew bootRun"
echo ""
echo "2. Start Community App (in a new terminal):"
echo "   cd $COMMUNITY_APP_DIR"
echo "   npm start"
echo ""
echo "Access the application at: http://localhost:9000"
echo "Default credentials:"
echo "  Username: mifos"
echo "  Password: password"
echo ""
echo "API Documentation: http://localhost:8080/fineract-provider/api-docs"
echo ""

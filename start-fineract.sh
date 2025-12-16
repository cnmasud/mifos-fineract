#!/bin/bash

echo "Starting Apache Fineract Backend..."
echo "===================================="

FINERACT_DIR="/workspaces/bank-cms/fineract"

if [ ! -d "$FINERACT_DIR" ]; then
    echo "Error: Fineract not found. Please run install.sh first."
    exit 1
fi

cd "$FINERACT_DIR"

# Ensure MySQL is running
sudo service mysql start

# Set Java 17
export JAVA_HOME=/usr/lib/jvm/java-17-openjdk-amd64
export PATH=$JAVA_HOME/bin:$PATH

echo ""
echo "Using Java version:"
java -version
echo ""
echo "Starting Fineract on port 8080..."
echo "API will be available at: http://localhost:8080/fineract-provider/api/v1"
echo ""

# Run Fineract with dev profile
./gradlew bootRun --args='--spring.profiles.active=dev'

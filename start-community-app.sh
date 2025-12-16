#!/bin/bash

echo "Starting Mifos X Community App..."
echo "=================================="

COMMUNITY_APP_DIR="/workspaces/bank-cms/community-app"

if [ ! -d "$COMMUNITY_APP_DIR" ]; then
    echo "Error: Community App not found. Please run install.sh first."
    exit 1
fi

cd "$COMMUNITY_APP_DIR"

echo ""
echo "Starting Community App on port 9000..."
echo "UI will be available at: http://localhost:9000"
echo ""
echo "Default login credentials:"
echo "  Username: mifos"
echo "  Password: password"
echo ""

# Start the development server
npm start

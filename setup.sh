#!/bin/bash

# Make all scripts executable
chmod +x /workspaces/bank-cms/install.sh
chmod +x /workspaces/bank-cms/start-fineract.sh
chmod +x /workspaces/bank-cms/start-community-app.sh
chmod +x /workspaces/bank-cms/manage-db.sh
chmod +x /workspaces/bank-cms/check_requirements.sh

echo "All scripts are now executable!"
echo ""
echo "Next steps:"
echo "1. Run: ./install.sh"
echo "2. After installation completes, run in Terminal 1: ./start-fineract.sh"
echo "3. After Fineract starts, run in Terminal 2: ./start-community-app.sh"
echo "4. Open http://localhost:9000 in your browser"
echo ""
echo "Default credentials: mifos / password"

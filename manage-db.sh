#!/bin/bash

echo "MySQL Database Management for Apache Fineract"
echo "=============================================="
echo ""

MYSQL_USER="mifos"
MYSQL_PASSWORD="password"

echo "Available commands:"
echo "1. Show databases"
echo "2. Check Fineract tenant database"
echo "3. Check Fineract default database"
echo "4. Reset databases (WARNING: deletes all data)"
echo "5. Backup databases"
echo "6. Exit"
echo ""

read -p "Enter your choice (1-6): " choice

case $choice in
    1)
        echo "Databases:"
        mysql -u $MYSQL_USER -p$MYSQL_PASSWORD -e "SHOW DATABASES;"
        ;;
    2)
        echo "Fineract Tenants database tables:"
        mysql -u $MYSQL_USER -p$MYSQL_PASSWORD fineract_tenants -e "SHOW TABLES;"
        ;;
    3)
        echo "Fineract Default database tables:"
        mysql -u $MYSQL_USER -p$MYSQL_PASSWORD fineract_default -e "SHOW TABLES;"
        ;;
    4)
        read -p "Are you sure you want to reset all databases? (yes/no): " confirm
        if [ "$confirm" == "yes" ]; then
            echo "Resetting databases..."
            mysql -u root -e "DROP DATABASE IF EXISTS fineract_tenants; CREATE DATABASE fineract_tenants;"
            mysql -u root -e "DROP DATABASE IF EXISTS fineract_default; CREATE DATABASE fineract_default;"
            mysql -u root -e "GRANT ALL PRIVILEGES ON fineract_tenants.* TO '$MYSQL_USER'@'localhost';"
            mysql -u root -e "GRANT ALL PRIVILEGES ON fineract_default.* TO '$MYSQL_USER'@'localhost';"
            echo "Databases reset. Restart Fineract to reinitialize."
        else
            echo "Reset cancelled."
        fi
        ;;
    5)
        BACKUP_DIR="/workspaces/bank-cms/backups"
        mkdir -p $BACKUP_DIR
        TIMESTAMP=$(date +%Y%m%d_%H%M%S)
        echo "Backing up databases to $BACKUP_DIR..."
        mysqldump -u $MYSQL_USER -p$MYSQL_PASSWORD fineract_tenants > "$BACKUP_DIR/fineract_tenants_$TIMESTAMP.sql"
        mysqldump -u $MYSQL_USER -p$MYSQL_PASSWORD fineract_default > "$BACKUP_DIR/fineract_default_$TIMESTAMP.sql"
        echo "Backup completed!"
        ;;
    6)
        echo "Exiting..."
        exit 0
        ;;
    *)
        echo "Invalid choice"
        ;;
esac

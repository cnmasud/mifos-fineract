# Apache Fineract Installation - Step by Step Commands

## Phase 1: Prepare Scripts

```bash
cd /workspaces/bank-cms
bash setup.sh
```

## Phase 2: Install Everything

```bash
./install.sh
```

**Time Required**: 15-20 minutes
**What it does**:
- Installs MySQL Server
- Installs Node.js 18.x
- Creates MySQL databases and users
- Clones Apache Fineract repository
- Builds Fineract (this is the longest step)
- Clones Mifos X Community App
- Installs npm dependencies
- Configures both applications

## Phase 3: Start Backend (Terminal 1)

After installation completes:

```bash
./start-fineract.sh
```

**Wait for**: "Started FineractApplication" message (takes 2-3 minutes)

## Phase 4: Start Frontend (Terminal 2)

Open a new terminal and run:

```bash
cd /workspaces/bank-cms
./start-community-app.sh
```

**Wait for**: "webpack compiled successfully" message

## Phase 5: Access Application

Open your web browser:
```
http://localhost:9000
```

Login with:
- Username: `mifos`
- Password: `password`

## Verification

### Check Backend API
```bash
curl -u mifos:password http://localhost:8080/fineract-provider/api/v1/offices
```

### Check Database
```bash
mysql -u mifos -ppassword -e "SHOW DATABASES;"
```

### Check Services
```bash
# Check if ports are open
sudo lsof -i :8080  # Fineract
sudo lsof -i :9000  # Community App
sudo lsof -i :3306  # MySQL
```

## If Something Goes Wrong

### Start Over
```bash
# Stop all services (Ctrl+C in terminals)
sudo service mysql stop

# Remove installations
rm -rf /workspaces/bank-cms/fineract
rm -rf /workspaces/bank-cms/community-app

# Run install again
./install.sh
```

### Check Logs

**Fineract logs** are visible in Terminal 1
**Community App logs** are visible in Terminal 2

### MySQL Issues
```bash
sudo service mysql status
sudo service mysql restart
```

### Port Conflicts
```bash
# Find and kill processes on ports
sudo lsof -i :8080 | grep LISTEN
sudo kill -9 <PID>
```

## After Successful Installation

You can use these scripts:

### Database Management
```bash
./manage-db.sh
```

### Restart Services

**Backend**:
```bash
./start-fineract.sh
```

**Frontend**:
```bash
./start-community-app.sh
```

## System Requirements Met

✓ Java 25.0.1 (already installed)
✓ Git (already installed)
✓ MySQL Server (will be installed)
✓ Node.js 18.x (will be installed)
✓ npm (comes with Node.js)

## Complete Command Sequence

```bash
# 1. Prepare
cd /workspaces/bank-cms
bash setup.sh

# 2. Install (wait 15-20 minutes)
./install.sh

# 3. Terminal 1 - Start Backend
./start-fineract.sh

# 4. Terminal 2 - Start Frontend (open new terminal)
cd /workspaces/bank-cms
./start-community-app.sh

# 5. Open browser to http://localhost:9000
# 6. Login: mifos / password
```

## Success Indicators

✓ MySQL service running
✓ Fineract shows "Started FineractApplication"
✓ Community App shows "webpack compiled successfully"
✓ Browser shows login page at localhost:9000
✓ Can login with mifos/password
✓ Dashboard loads with menu options

## First Time Setup in Application

After logging in:

1. Navigate to Admin → Organization → Offices
2. Navigate to Admin → Users (create additional users)
3. Navigate to Admin → System → Configuration (review settings)
4. Create your first client: Clients → + Create Client

## Documentation

- Full docs: README.md
- Quick reference: QUICK_START.md
- This guide: INSTALLATION_STEPS.md

# 🚨 CRITICAL: DOCKER REQUIRED

## ⚠️ BEFORE YOU START

**Docker is NOT installed on your system!**

This project **REQUIRES** Docker Desktop to run. You must install it first.

## Install Docker Now

### Download
https://www.docker.com/products/docker-desktop/

### Installation Steps
1. Download Docker Desktop for Windows
2. Run the installer
3. **Restart your computer** (important!)
4. Start Docker Desktop
5. Wait for Docker to fully start (check system tray icon)

### Verify Installation
Open PowerShell or CMD and run:
```bash
docker --version
docker-compose --version
```

You should see version numbers.

## Why Docker?

This project uses Docker to run:
- PostgreSQL database
- Apache Airflow (scheduler + webserver)
- All dependencies and services

Without Docker, nothing will work!

## After Docker is Installed

1. Open PowerShell in this directory
2. Run: `.\run_pipeline.bat`
3. Wait for services to start
4. Open http://localhost:8080

## Alternative (If you cannot install Docker)

You would need to manually install:
- PostgreSQL 15
- Python 3.11+
- Apache Airflow
- All Python dependencies
- Configure everything manually

**This is NOT recommended** and would take several hours.

---

## Quick Commands (After Docker is installed)

```bash
# Start everything
docker-compose up -d

# Check status
docker-compose ps

# Stop everything
docker-compose down

# View logs
docker-compose logs -f
```

## Get Help

- Docker Installation: https://docs.docker.com/desktop/install/windows-install/
- Docker Tutorial: https://docs.docker.com/get-started/
- Project Setup: See QUICKSTART.md
- Troubleshooting: See SETUP_GUIDE.md

---

**DO NOT PROCEED** until Docker is installed and running!

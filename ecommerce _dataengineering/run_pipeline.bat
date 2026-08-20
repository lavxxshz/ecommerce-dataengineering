@echo off
echo ==========================================
echo E-Commerce Data Pipeline - Quick Start
echo ==========================================

REM Check Docker
docker --version >nul 2>&1
if %errorlevel% neq 0 (
    echo ERROR: Docker not found. Please install Docker Desktop first.
    echo Download from: https://www.docker.com/products/docker-desktop/
    exit /b 1
)

REM Create directories
echo Creating directories...
if not exist airflow\logs mkdir airflow\logs
if not exist airflow\plugins mkdir airflow\plugins
if not exist data\generated mkdir data\generated

REM Copy env file
if not exist .env (
    echo Creating .env file...
    copy .env.example .env
)

REM Start Docker Compose
echo Starting Docker containers...
docker-compose up -d

echo.
echo Waiting for services to start (60 seconds)...
timeout /t 60 /nobreak >nul

echo.
echo ==========================================
echo Services Started!
echo ==========================================
echo.
echo Airflow Web UI: http://localhost:8080
echo   Username: admin
echo   Password: admin
echo.
echo PostgreSQL:
echo   Host: localhost
echo   Port: 5432
echo   Database: ecommerce
echo   User: ecommerce_user
echo   Password: change_me_secure_password
echo.
echo Next Steps:
echo 1. Open http://localhost:8080 in browser
echo 2. Login with admin/admin
echo 3. Find 'ecommerce_etl_pipeline' DAG
echo 4. Toggle it ON and trigger manually
echo 5. Wait 5-10 minutes for completion
echo.
echo To check status:
echo   docker-compose ps
echo.
echo To view logs:
echo   docker-compose logs -f
echo.
echo To stop:
echo   docker-compose down
echo.
pause

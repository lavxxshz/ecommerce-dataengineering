# Quick Start Guide - 15 Minutes to Running Pipeline

## Prerequisites Check ✓
- [ ] Windows OS (detected)
- [ ] Docker Desktop installed
- [ ] Git installed ✓
- [ ] Python 3.11+ installed ✓

## ⚠️ CRITICAL: Install Docker First

Docker is **NOT installed** on your system. You must install it before proceeding.

### Install Docker Desktop for Windows

1. **Download**: https://www.docker.com/products/docker-desktop/
2. **Run installer**: `Docker Desktop Installer.exe`
3. **Restart computer** when prompted
4. **Verify installation**:
```bash
docker --version
docker-compose --version
```

Expected output:
```
Docker version 24.x.x
Docker Compose version v2.x.x
```

## Fast Setup (After Docker is Installed)

### Option 1: Automated (Windows)
```bash
# Double-click this file:
run_pipeline.bat
```

### Option 2: Manual Setup

```bash
# 1. Create directories
mkdir airflow\logs
mkdir airflow\plugins
mkdir data\generated

# 2. Create environment file
copy .env.example .env

# 3. Start Docker containers
docker-compose up -d

# 4. Wait 60 seconds for initialization
# Then open: http://localhost:8080
```

## Access Services

### Airflow Web UI
- **URL**: http://localhost:8080
- **Username**: `admin`
- **Password**: `admin`

### PostgreSQL Database
- **Host**: `localhost`
- **Port**: `5432`
- **Database**: `ecommerce`
- **User**: `ecommerce_user`
- **Password**: `change_me_secure_password`

## Run the Pipeline

1. **Open Airflow**: http://localhost:8080
2. **Login**: admin / admin
3. **Find DAG**: `ecommerce_etl_pipeline`
4. **Toggle ON**: Click the toggle switch
5. **Trigger**: Click the play button (▶)
6. **Monitor**: Watch tasks turn green
7. **Wait**: ~5-10 minutes for completion

## Verify Data

```bash
# Connect to database
docker exec -it ecommerce_postgres psql -U ecommerce_user -d ecommerce

# Check data
SELECT COUNT(*) FROM analytics.fact_sales;
SELECT COUNT(*) FROM analytics.dim_customer;
SELECT COUNT(*) FROM analytics.dim_product;

# Should see thousands of records
```

## Quick Commands

```bash
# Check services status
docker-compose ps

# View logs
docker-compose logs -f airflow-scheduler

# Stop everything
docker-compose down

# Restart
docker-compose restart

# Full reset (delete all data)
docker-compose down -v
docker-compose up -d
```

## Troubleshooting

### Docker not running
```bash
# Start Docker Desktop application
# Wait for it to fully start (icon in system tray)
```

### Port 5432 already in use
```bash
# Stop existing PostgreSQL
# Services → PostgreSQL → Stop
# Or change port in docker-compose.yml
```

### Port 8080 already in use
```bash
# Change in docker-compose.yml:
# "8081:8080" instead of "8080:8080"
```

### Containers not starting
```bash
docker-compose down -v
docker-compose up -d
docker-compose logs -f
```

### Pipeline fails
```bash
# Check Airflow logs
docker-compose logs airflow-scheduler

# Check Airflow webserver
docker-compose logs airflow-webserver

# Restart pipeline
# In Airflow UI: Clear → Trigger
```

## Next Steps

Once pipeline completes successfully:

1. ✅ **Query Data**
   - See `sql/queries/analytics_queries.sql`
   - Run queries in PostgreSQL

2. ✅ **Connect Power BI**
   - See `dashboards/powerbi_guide.md`
   - Create visualizations

3. ✅ **Explore Code**
   - Python: `src/`
   - dbt models: `dbt/models/`
   - Airflow DAG: `airflow/dags/`

4. ✅ **Read Documentation**
   - `ARCHITECTURE.md` - System design
   - `INTERVIEW_PREP.md` - Interview questions
   - `README.md` - Full documentation

## Expected Results

After successful run:

| Table | Expected Count |
|-------|---------------|
| raw.customers | ~10,100 |
| raw.products | 1,000 |
| raw.orders | ~50,250 |
| raw.order_items | ~125,000 |
| staging.customers | ~10,000 |
| staging.products | ~999 |
| staging.orders | ~49,000 |
| analytics.fact_sales | ~120,000 |
| analytics.dim_customer | ~10,000 |
| analytics.dim_product | ~999 |

## Performance

- **Data Generation**: 1-2 minutes
- **Raw Load**: 1-2 minutes
- **Staging Clean**: 1 minute
- **dbt Transform**: 2-3 minutes
- **Total**: 5-10 minutes

## Getting Help

### Check Logs
```bash
# All services
docker-compose logs

# Specific service
docker-compose logs airflow-scheduler
docker-compose logs postgres
```

### Connect to Containers
```bash
# Airflow
docker exec -it ecommerce_airflow_webserver bash

# PostgreSQL
docker exec -it ecommerce_postgres psql -U ecommerce_user -d ecommerce
```

### Common Issues

**Issue**: Airflow DAG not visible
**Solution**: 
```bash
docker-compose restart airflow-scheduler airflow-webserver
# Wait 30 seconds, refresh browser
```

**Issue**: Database connection failed
**Solution**:
```bash
# Check PostgreSQL is running
docker-compose ps
# Should show ecommerce_postgres as healthy
```

**Issue**: Out of memory
**Solution**:
- Docker Desktop → Settings → Resources
- Increase Memory to 8GB
- Apply & Restart

## Success Checklist

- [ ] Docker Desktop installed and running
- [ ] Containers started: `docker-compose ps` shows all running
- [ ] Airflow accessible at localhost:8080
- [ ] Can login to Airflow (admin/admin)
- [ ] DAG `ecommerce_etl_pipeline` visible
- [ ] DAG triggered and running
- [ ] All tasks completed (green)
- [ ] Data in analytics tables
- [ ] Can run SQL queries
- [ ] Ready for Power BI connection

## Clean Up

```bash
# Stop containers (keep data)
docker-compose down

# Stop and delete all data
docker-compose down -v

# Remove images (optional)
docker-compose down --rmi all -v
```

---

**Estimated Time**: 15 minutes (after Docker is installed)
**Difficulty**: Beginner-friendly
**Support**: Check logs and GitHub issues

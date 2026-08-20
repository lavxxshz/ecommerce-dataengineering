# Complete Setup and Execution Guide

## Step-by-Step Execution

### Step 1: Install Docker Desktop
**Note: Docker is required but NOT currently installed on your system**

1. Download Docker Desktop for Windows from: https://www.docker.com/products/docker-desktop/
2. Run the installer
3. Restart your computer if prompted
4. Verify installation:
```bash
docker --version
docker-compose --version
```

### Step 2: Prepare Project
```bash
# Create directories
mkdir -p airflow/logs airflow/plugins data/generated

# Copy environment file
cp .env.example .env
```

### Step 3: Start Infrastructure
```bash
# Start all services (PostgreSQL, Airflow)
docker-compose up -d

# Check services are running
docker-compose ps

# Expected output:
# - ecommerce_postgres (healthy)
# - ecommerce_airflow_init (completed)
# - ecommerce_airflow_webserver (running)
# - ecommerce_airflow_scheduler (running)
```

### Step 4: Access Airflow
1. Open browser: http://localhost:8080
2. Login credentials:
   - Username: `admin`
   - Password: `admin`

### Step 5: Run the Pipeline
1. In Airflow UI, click on "DAGs"
2. Find `ecommerce_etl_pipeline`
3. Toggle the DAG to "ON"
4. Click the play button (▶) to trigger manually
5. Watch the DAG run (should take 5-10 minutes)

### Step 6: Verify Data
```bash
# Connect to PostgreSQL
docker exec -it ecommerce_postgres psql -U ecommerce_user -d ecommerce

# Check raw data
\dt raw.*

# Check staging data
SELECT COUNT(*) FROM staging.customers;
SELECT COUNT(*) FROM staging.products;
SELECT COUNT(*) FROM staging.orders;

# Check analytics data
SELECT COUNT(*) FROM analytics.fact_sales;
SELECT COUNT(*) FROM analytics.dim_customer;

# Exit
\q
```

### Step 7: Run Analytics Queries
```bash
docker exec -it ecommerce_postgres psql -U ecommerce_user -d ecommerce

# Total revenue
SELECT SUM(revenue) as total_revenue, SUM(profit) as total_profit 
FROM analytics.fact_sales;

# Top 10 products
SELECT p.product_name, SUM(f.revenue) as revenue
FROM analytics.fact_sales f
JOIN analytics.dim_product p ON f.product_key = p.product_key
GROUP BY p.product_name
ORDER BY revenue DESC
LIMIT 10;
```

### Step 8: Connect Power BI
1. Open Power BI Desktop
2. Get Data → Database → PostgreSQL
3. Server: `localhost`
4. Database: `ecommerce`
5. Click OK
6. Authentication:
   - Username: `ecommerce_user`
   - Password: `change_me_secure_password`
7. Select tables from `analytics` schema:
   - dim_customer
   - dim_product
   - dim_date
   - fact_sales
   - fact_orders

### Step 9: Stop Services
```bash
# Stop all containers
docker-compose down

# Stop and remove all data (reset)
docker-compose down -v
```

## Troubleshooting

### Issue: Docker not installed
**Solution:** Follow Step 1 above to install Docker Desktop

### Issue: Port 5432 already in use
**Solution:** 
```bash
# Stop existing PostgreSQL
# Windows: Services → Stop PostgreSQL service
# Or change port in docker-compose.yml: "5433:5432"
```

### Issue: Port 8080 already in use
**Solution:** Change port in docker-compose.yml: "8081:8080"

### Issue: Airflow DAG not appearing
**Solution:**
```bash
docker exec -it ecommerce_airflow_scheduler airflow dags list
docker-compose restart airflow-scheduler airflow-webserver
```

### Issue: Permission denied on directories
**Solution:**
```bash
# Windows PowerShell (as Administrator)
icacls airflow /grant Everyone:F /T
icacls data /grant Everyone:F /T
```

## Project Demo Checklist

- [ ] Docker Desktop installed and running
- [ ] Docker containers started successfully
- [ ] Airflow webserver accessible at localhost:8080
- [ ] ETL pipeline triggered and completed
- [ ] Data loaded in raw schema
- [ ] Data cleaned and in staging schema
- [ ] dbt models executed successfully
- [ ] Analytics tables populated
- [ ] SQL queries return results
- [ ] Power BI connected to database
- [ ] Dashboard displays metrics

## Quick Commands Reference

```bash
# Start everything
docker-compose up -d

# Check status
docker-compose ps

# View logs
docker-compose logs -f

# Stop everything
docker-compose down

# Restart Airflow
docker-compose restart airflow-webserver airflow-scheduler

# Connect to PostgreSQL
docker exec -it ecommerce_postgres psql -U ecommerce_user -d ecommerce

# Run dbt manually
docker exec -it ecommerce_airflow_webserver bash -c "cd /opt/airflow/dbt && dbt run --profiles-dir ."

# Generate data manually
docker exec -it ecommerce_airflow_webserver python /opt/airflow/src/data_generator.py
```

## Expected Results

After successful execution:
- **Raw layer:** ~100K+ records total across 6 tables
- **Staging layer:** ~90K+ clean records (after removing bad data)
- **Analytics layer:** 
  - fact_sales: ~100K+ transactions
  - dim_customer: ~10K customers
  - dim_product: ~1K products
  - dim_date: 2,500+ dates

## Performance Notes

- Full pipeline execution: 5-10 minutes
- Data generation: 1-2 minutes
- Data loading: 1-2 minutes
- dbt transformations: 2-3 minutes
- Total data size: ~50MB

## Next Steps

1. ✅ Complete setup
2. ✅ Run pipeline successfully
3. ✅ Create Power BI dashboard
4. 📝 Customize for your needs
5. 📝 Add to GitHub
6. 📝 Add to resume
7. 📝 Prepare for interviews

# E-Commerce End-to-End Data Engineering Pipeline

![Project Status](https://img.shields.io/badge/status-active-success.svg)
![Python](https://img.shields.io/badge/python-3.11+-blue.svg)
![PostgreSQL](https://img.shields.io/badge/postgresql-15-blue.svg)
![Apache Airflow](https://img.shields.io/badge/airflow-2.8.0-orange.svg)
![dbt](https://img.shields.io/badge/dbt-1.7.4-orange.svg)
![Docker](https://img.shields.io/badge/docker-ready-blue.svg)

## 📋 Project Overview

A complete, production-style data engineering project demonstrating end-to-end ETL pipeline implementation for an e-commerce platform. This project showcases real-world data engineering concepts including data ingestion, transformation, orchestration, data quality management, and analytics.

## 🎯 Business Problem

E-commerce companies generate massive amounts of transactional data daily. This project builds a scalable data pipeline that:
- Ingests raw e-commerce data from multiple sources
- Validates and cleans data to ensure quality
- Transforms data into analytics-ready dimensional models
- Provides business insights through SQL analytics
- Visualizes KPIs in Power BI dashboards
- Automates the entire workflow using Apache Airflow

## 🏗️ Architecture

```
┌─────────────────────┐
│   Data Generation   │
│   (Python/Faker)    │
└──────────┬──────────┘
           │
           v
┌─────────────────────┐
│   CSV Files         │
│  (Data Source)      │
└──────────┬──────────┘
           │
           v
┌─────────────────────┐
│ Python Ingestion    │
│  (pandas/SQLAlchemy)│
└──────────┬──────────┘
           │
           v
┌─────────────────────┐
│  PostgreSQL - RAW   │
│  (As-is data)       │
└──────────┬──────────┘
           │
           v
┌─────────────────────┐
│  Data Validation    │
│  (Python/pandas)    │
└──────────┬──────────┘
           │
           v
┌─────────────────────┐
│ PostgreSQL-STAGING  │
│  (Cleaned data)     │
└──────────┬──────────┘
           │
           v
┌─────────────────────┐
│   dbt Transform     │
│  (SQL/dbt)          │
└──────────┬──────────┘
           │
           v
┌─────────────────────┐
│ PostgreSQL-ANALYTICS│
│  (Star Schema)      │
└──────────┬──────────┘
           │
           v
┌─────────────────────┐
│   Power BI          │
│   (Dashboard)       │
└─────────────────────┘

Orchestration: Apache Airflow
Containerization: Docker
```

## 🛠️ Technology Stack

| Layer | Technology |
|-------|-----------|
| **Programming** | Python 3.11+ |
| **Database** | PostgreSQL 15 |
| **Data Processing** | pandas, SQLAlchemy |
| **Transformation** | dbt (Data Build Tool) |
| **Orchestration** | Apache Airflow 2.8.0 |
| **Containerization** | Docker, Docker Compose |
| **Visualization** | Microsoft Power BI |
| **Testing** | pytest, dbt tests |
| **Version Control** | Git, GitHub |

## 📊 Data Model

### Raw Layer
- `raw.customers` - Customer master data
- `raw.products` - Product catalog
- `raw.orders` - Order headers
- `raw.order_items` - Order line items
- `raw.payments` - Payment transactions
- `raw.shipments` - Shipping information

### Staging Layer
- `staging.customers` - Cleaned customer data
- `staging.products` - Validated product data
- `staging.orders` - Cleaned order data
- `staging.order_items` - Validated order items
- `staging.payments` - Cleaned payment data
- `staging.shipments` - Cleaned shipment data

### Analytics Layer (Star Schema)
**Dimension Tables:**
- `analytics.dim_customer` - Customer dimension
- `analytics.dim_product` - Product dimension
- `analytics.dim_date` - Date dimension

**Fact Tables:**
- `analytics.fact_sales` - Sales transactions (grain: order item level)
- `analytics.fact_orders` - Order summary (grain: order level)

## 📁 Project Structure

```
ecommerce-data-engineering-pipeline/
│
├── airflow/
│   └── dags/
│       └── ecommerce_etl_dag.py         # Main ETL orchestration
│
├── dbt/
│   ├── models/
│   │   ├── staging/                      # Staging models
│   │   │   ├── stg_customers.sql
│   │   │   ├── stg_products.sql
│   │   │   ├── stg_orders.sql
│   │   │   ├── stg_order_items.sql
│   │   │   └── schema.yml
│   │   └── marts/                        # Analytics models
│   │       ├── dim_customer.sql
│   │       ├── dim_product.sql
│   │       ├── dim_date.sql
│   │       ├── fact_sales.sql
│   │       └── fact_orders.sql
│   ├── dbt_project.yml
│   └── profiles.yml
│
├── src/
│   ├── data_generator.py                 # Generate sample data
│   ├── ingestion/
│   │   ├── db_connection.py              # Database connection manager
│   │   └── data_loader.py                # Load CSV to PostgreSQL
│   └── transformation/
│       └── data_cleaner.py               # Data validation & cleaning
│
├── sql/
│   ├── ddl/
│   │   ├── 01_create_schemas.sql
│   │   ├── 02_create_raw_tables.sql
│   │   ├── 03_create_staging_tables.sql
│   │   └── 04_create_analytics_tables.sql
│   └── queries/
│       └── analytics_queries.sql         # Business analytics queries
│
├── data/
│   └── generated/                        # Generated CSV files
│
├── docker-compose.yml                    # Docker orchestration
├── requirements.txt                      # Python dependencies
├── .env.example                          # Environment variables template
├── .gitignore
└── README.md
```

## 🚀 Setup Instructions

### Prerequisites
- Docker Desktop installed
- Git installed
- Power BI Desktop (Windows) or alternative BI tool
- 8GB RAM minimum recommended

### Installation

1. **Clone the repository**
```bash
git clone https://github.com/yourusername/ecommerce-data-engineering-pipeline.git
cd ecommerce-data-engineering-pipeline
```

2. **Create environment file**
```bash
cp .env.example .env
```

3. **Create required directories**
```bash
mkdir -p airflow/logs airflow/plugins data/generated
```

4. **Start Docker containers**
```bash
docker-compose up -d
```

5. **Wait for services to start** (2-3 minutes)
```bash
docker-compose ps
```

6. **Access Airflow Web UI**
- URL: http://localhost:8080
- Username: `admin`
- Password: `admin`

7. **Trigger the ETL pipeline**
- Navigate to DAGs
- Find `ecommerce_etl_pipeline`
- Click the play button to trigger

## 🔄 Pipeline Flow

The `ecommerce_etl_pipeline` DAG executes the following tasks:

1. **generate_data** - Generate realistic e-commerce data with quality issues
2. **load_raw_data** - Load CSV files to PostgreSQL raw layer
3. **clean_and_stage_data** - Validate and clean data, load to staging
4. **validate_data_quality** - Run data quality checks
5. **run_dbt_models** - Execute dbt transformations (staging → analytics)
6. **run_dbt_tests** - Run dbt tests for data validation

## 📈 Data Quality

### Intentional Data Issues
The generated data includes realistic quality problems:
- Duplicate records (1-2%)
- Missing values (1-5%)
- Invalid prices (negative values)
- Orphan records (invalid foreign keys)
- Data formatting issues

### Data Quality Checks
- Duplicate detection and removal
- Null value validation
- Referential integrity checks
- Business rule validation
- dbt schema tests

## 🧪 Testing

### Python Tests
```bash
docker exec -it ecommerce_airflow_webserver pytest /opt/airflow/tests/
```

### dbt Tests
```bash
docker exec -it ecommerce_airflow_webserver bash -c "cd /opt/airflow/dbt && dbt test --profiles-dir ."
```

## 📊 Power BI Dashboard

### Connection Setup
1. Open Power BI Desktop
2. Get Data → PostgreSQL
3. Server: `localhost:5432`
4. Database: `ecommerce`
5. Username: `ecommerce_user`
6. Password: `change_me_secure_password`

### Recommended Visualizations
- **KPIs:** Total Revenue, Orders, Customers, Profit
- **Trends:** Monthly revenue, Order volume
- **Top N:** Products, Customers, Categories
- **Geographic:** Revenue by country/state
- **Distribution:** Payment methods, Order status

## 🔍 Sample Analytics Queries

Check `sql/queries/analytics_queries.sql` for 15+ pre-built analytical queries including:
- Revenue and profit analysis
- Customer lifetime value
- Product performance
- Shipping metrics
- Cohort analysis

Example:
```sql
-- Top 10 products by revenue
SELECT 
    p.product_name,
    p.category,
    SUM(f.revenue) as total_revenue,
    SUM(f.quantity) as total_sold
FROM analytics.fact_sales f
JOIN analytics.dim_product p ON f.product_key = p.product_key
GROUP BY p.product_name, p.category
ORDER BY total_revenue DESC
LIMIT 10;
```

## 🎓 Learning Outcomes

- ETL vs ELT architectures
- Data warehouse design (Star schema, dimensional modeling)
- Data quality and validation patterns
- Workflow orchestration with Airflow
- Modern SQL transformations with dbt
- Docker containerization
- Python data engineering patterns
- PostgreSQL optimization

## 🔐 Security

- No hardcoded credentials
- Environment variables for configuration
- `.env` excluded from version control
- Database user with limited permissions

## 🐛 Troubleshooting

### Docker containers not starting
```bash
docker-compose down -v
docker-compose up -d
```

### Airflow DAG not showing
```bash
docker exec -it ecommerce_airflow_scheduler airflow dags list
```

### Database connection issues
```bash
docker exec -it ecommerce_postgres psql -U ecommerce_user -d ecommerce
```

### Check logs
```bash
docker-compose logs -f airflow-scheduler
```

## 🚀 Future Improvements

**Level 1 (Basic)**
- Add email alerts on pipeline failure
- Implement incremental loading
- Add more data quality checks
- Create additional dashboards

**Level 2 (Intermediate)**
- REST API for data ingestion
- Real-time data streaming (Kafka)
- Add CI/CD pipeline
- Implement data lineage tracking

**Level 3 (Advanced)**
- Cloud deployment (AWS/Azure/GCP)
- Object storage integration (S3/Azure Blob)
- Spark for large-scale processing
- Machine learning integration

## 📝 Resume Bullet Points

- Built end-to-end ETL pipeline processing 50,000+ e-commerce transactions using Python, PostgreSQL, Apache Airflow, and dbt
- Designed star schema data warehouse with dimension and fact tables, enabling efficient business intelligence queries
- Implemented data quality framework detecting and resolving data issues including duplicates, missing values, and referential integrity violations
- Orchestrated automated daily data pipelines using Apache Airflow with error handling, retry logic, and monitoring
- Created 15+ analytical SQL queries and Power BI dashboards providing insights on revenue, customer behavior, and product performance
- Containerized entire data infrastructure using Docker Compose for reproducible deployments

## 🤝 Contributing

Contributions welcome! Please read CONTRIBUTING.md for guidelines.

## 📄 License

This project is licensed under the MIT License - see LICENSE file for details.

## 👤 Author

Your Name - Data Engineering Portfolio Project

## 🙏 Acknowledgments

- Apache Airflow community
- dbt community
- PostgreSQL documentation
- Data engineering best practices from industry leaders

---

⭐ Star this repository if you found it helpful!

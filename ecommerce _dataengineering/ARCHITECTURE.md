# System Architecture Documentation

## Overview

This document provides detailed architectural insights into the E-Commerce Data Engineering Pipeline project.

## Architecture Diagram

```
┌─────────────────────────────────────────────────────────────────┐
│                        DATA SOURCES                              │
│                                                                  │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐         │
│  │  customers   │  │   products   │  │    orders    │         │
│  │   .csv       │  │    .csv      │  │    .csv      │  ...    │
│  └──────────────┘  └──────────────┘  └──────────────┘         │
└─────────────────────────────────────────────────────────────────┘
                              │
                              │ Python Ingestion
                              │ (pandas + SQLAlchemy)
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│                     POSTGRESQL - RAW LAYER                       │
│                                                                  │
│  raw.customers  │  raw.products  │  raw.orders                  │
│  raw.order_items  │  raw.payments  │  raw.shipments            │
│                                                                  │
│  Purpose: Store data as-is from source                          │
│  Characteristics: No constraints, accepts dirty data             │
└─────────────────────────────────────────────────────────────────┘
                              │
                              │ Python Transformation
                              │ (Data Cleaning & Validation)
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│                   POSTGRESQL - STAGING LAYER                     │
│                                                                  │
│  staging.customers  │  staging.products  │  staging.orders      │
│  staging.order_items  │  staging.payments  │  staging.shipments│
│                                                                  │
│  Purpose: Store cleaned, validated data                         │
│  Characteristics: Enforced constraints, FK relationships         │
└─────────────────────────────────────────────────────────────────┘
                              │
                              │ dbt Transformation
                              │ (SQL-based modeling)
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│                 POSTGRESQL - ANALYTICS LAYER                     │
│                        (Star Schema)                             │
│                                                                  │
│  ┌─────────────────────────────────────────────────────┐       │
│  │              DIMENSION TABLES                        │       │
│  │  ┌──────────────┐  ┌──────────────┐  ┌──────────┐ │       │
│  │  │dim_customer  │  │ dim_product  │  │ dim_date │ │       │
│  │  └──────────────┘  └──────────────┘  └──────────┘ │       │
│  └─────────────────────────────────────────────────────┘       │
│                              │                                  │
│                              │ Star Schema Joins                │
│                              ▼                                  │
│  ┌─────────────────────────────────────────────────────┐       │
│  │               FACT TABLES                            │       │
│  │  ┌──────────────┐  ┌──────────────┐                │       │
│  │  │  fact_sales  │  │ fact_orders  │                │       │
│  │  └──────────────┘  └──────────────┘                │       │
│  └─────────────────────────────────────────────────────┘       │
└─────────────────────────────────────────────────────────────────┘
                              │
                              │ ODBC/PostgreSQL Driver
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│                       POWER BI DASHBOARD                         │
│                                                                  │
│  Executive Summary  │  Product Analysis  │  Customer Analysis   │
└─────────────────────────────────────────────────────────────────┘

═══════════════════════════════════════════════════════════════════
                       ORCHESTRATION LAYER
═══════════════════════════════════════════════════════════════════

┌─────────────────────────────────────────────────────────────────┐
│                      APACHE AIRFLOW                              │
│                                                                  │
│  DAG: ecommerce_etl_pipeline                                    │
│  ┌────────────────────────────────────────────────────┐        │
│  │                                                     │        │
│  │  generate_data → load_raw → clean_stage →          │        │
│  │  validate_quality → run_dbt → test_dbt             │        │
│  │                                                     │        │
│  └────────────────────────────────────────────────────┘        │
│                                                                  │
│  Features: Scheduling, Monitoring, Retry Logic, Logging         │
└─────────────────────────────────────────────────────────────────┘

═══════════════════════════════════════════════════════════════════
                     INFRASTRUCTURE LAYER
═══════════════════════════════════════════════════════════════════

┌─────────────────────────────────────────────────────────────────┐
│                       DOCKER COMPOSE                             │
│                                                                  │
│  ┌───────────┐  ┌──────────┐  ┌──────────┐  ┌──────────┐     │
│  │ PostgreSQL│  │ Airflow  │  │ Airflow  │  │ Airflow  │     │
│  │ Container │  │  Init    │  │Webserver │  │Scheduler │     │
│  └───────────┘  └──────────┘  └──────────┘  └──────────┘     │
│       │              │              │              │            │
│  ┌─────────────────────────────────────────────────────┐      │
│  │              Docker Network Bridge                   │      │
│  └─────────────────────────────────────────────────────┘      │
└─────────────────────────────────────────────────────────────────┘
```

## Layer Responsibilities

### 1. Raw Layer (Bronze)
**Purpose**: Immutable landing zone for source data

**Characteristics**:
- Exact copy of source data
- Minimal to no transformation
- No data quality enforcement
- Includes ingestion timestamp
- Append-only (in production scenarios)

**Benefits**:
- Data lineage and audit trail
- Ability to reprocess if staging logic changes
- Historical record of source data

### 2. Staging Layer (Silver)
**Purpose**: Cleaned and validated business data

**Transformations**:
- Remove duplicates
- Handle missing values
- Fix data types
- Enforce referential integrity
- Standardize formats
- Apply business rules

**Characteristics**:
- Enforced constraints (PK, FK, NOT NULL)
- Relational structure preserved
- Ready for dimensional modeling

### 3. Analytics Layer (Gold)
**Purpose**: Business-ready dimensional model

**Design**: Star Schema
- **Dimensions**: Descriptive attributes (who, what, where, when)
- **Facts**: Measurable events (metrics, transactions)

**Benefits**:
- Optimized for BI queries
- Fast aggregations
- Intuitive for business users
- Denormalized for performance

## Data Flow Details

### Step 1: Data Generation
```python
# Generate realistic e-commerce data
Faker library → CSV files
- Introduces intentional quality issues
- Configurable data volume
- Realistic distributions
```

### Step 2: Extraction & Load to Raw
```python
# Python + pandas + SQLAlchemy
CSV → pandas DataFrame → PostgreSQL raw tables
- Bulk inserts (batch size: 1000)
- Error handling with logging
- Adds ingestion_timestamp
```

### Step 3: Transformation to Staging
```python
# Data cleaning pipeline
raw tables → pandas cleaning logic → staging tables
- Duplicate removal
- Null handling
- Referential integrity checks
- Data type validation
```

### Step 4: dbt Transformations
```sql
# SQL-based modeling
staging tables → dbt models → analytics tables
- Staging models (views)
- Dimensional models (tables)
- Calculated metrics
- Date dimension generation
```

### Step 5: Orchestration
```python
# Airflow DAG
Scheduler → Executor → Tasks → Success/Failure
- Task dependencies
- Retry logic
- Logging
- Monitoring
```

## Technology Decisions

### Why PostgreSQL?
✅ **Chosen for:**
- Excellent SQL feature support
- Strong data integrity
- Open-source
- Good analytics performance
- Wide tool compatibility

❌ **Not ideal for:**
- Petabyte-scale data
- Real-time streaming
- Extreme horizontal scaling

**When to migrate:**
- Data > 10TB
- Query response time > acceptable SLA
- Need for columnar storage

### Why Apache Airflow?
✅ **Chosen for:**
- Python-native (matches skills)
- Rich ecosystem
- Strong community
- Excellent monitoring
- Flexible scheduling

**Alternatives considered:**
- **Prefect**: More modern, but less mature
- **Luigi**: Simpler, but less feature-rich
- **Dagster**: Asset-oriented, different paradigm

### Why dbt?
✅ **Chosen for:**
- SQL-based (accessible)
- Version control for transformations
- Built-in testing
- Documentation generation
- Modular approach

**Alternatives:**
- **Pure SQL scripts**: Hard to maintain
- **Python (pandas)**: Doesn't scale well
- **Spark**: Overkill for this scale

### Why Docker?
✅ **Chosen for:**
- Environment consistency
- Easy setup
- Service isolation
- Reproducibility

**Production considerations:**
- Replace with Kubernetes for orchestration
- Use managed services (RDS, MWAA)
- Add monitoring (Prometheus, Grafana)

## Scalability Considerations

### Current Capacity
- **Data volume**: 50K-500K records
- **Refresh frequency**: Daily batch
- **Query performance**: < 5 seconds
- **Infrastructure**: Single machine

### Scaling Strategy

#### To 1M-10M records:
1. Add PostgreSQL indexes
2. Implement table partitioning (by date)
3. Use connection pooling
4. Optimize dbt models (incremental)

#### To 10M-100M records:
1. Migrate to columnar storage (TimescaleDB, Citus)
2. Implement parallel processing in Python
3. Consider distributed Airflow (CeleryExecutor)
4. Add caching layer (Redis)

#### To 100M+ records:
1. Migrate to cloud data warehouse (Snowflake, BigQuery, Redshift)
2. Use Spark for transformations
3. Implement data lake architecture (S3 + Parquet)
4. Use Kafka for streaming ingestion
5. Separate OLTP and OLAP workloads

## Data Model Deep Dive

### Entity Relationship

```
┌─────────────┐
│  CUSTOMER   │
│             │
│ customer_id │◄───┐
│ name        │    │
│ email       │    │
│ location    │    │
└─────────────┘    │
                   │ 1:N
                   │
┌─────────────┐    │
│   ORDER     │    │
│             │    │
│ order_id    │────┘
│ customer_id │
│ order_date  │◄───┐
└─────────────┘    │
       │ 1:N       │ 1:N
       │           │
       ▼           │
┌─────────────┐    │
│ ORDER_ITEM  │    │
│             │    │
│ item_id     │    │
│ order_id    │────┘
│ product_id  │────┐
│ quantity    │    │
│ price       │    │
└─────────────┘    │
                   │ N:1
                   │
┌─────────────┐    │
│   PRODUCT   │    │
│             │◄───┘
│ product_id  │
│ name        │
│ category    │
│ price       │
└─────────────┘
```

### Star Schema

```
        ┌──────────────┐
        │ dim_customer │
        │ (customer_key│
        │  attributes) │
        └──────┬───────┘
               │
               │ FK
               ▼
┌──────────────┼──────────────┐
│              │              │
│         fact_sales          │
│  ┌───────────────────────┐  │
│  │ sales_key (PK)        │  │
│  │ customer_key (FK) ────┼──┘
│  │ product_key (FK) ─────┼──┐
│  │ date_key (FK) ────────┼──┼──┐
│  │ quantity              │  │  │
│  │ revenue               │  │  │
│  │ profit                │  │  │
│  └───────────────────────┘  │  │
└─────────────────────────────┘  │  │
                                 │  │
                 ┌───────────────┘  │
                 │                  │
        ┌────────▼──────┐           │
        │ dim_product   │           │
        │ (product_key  │           │
        │  attributes)  │           │
        └───────────────┘           │
                                    │
                        ┌───────────▼────┐
                        │   dim_date     │
                        │   (date_key    │
                        │    date attrs) │
                        └────────────────┘
```

### Grain Definition

**fact_sales**: One row per order line item
- Highest granularity
- Allows product-level analysis
- ~100K-200K rows for 50K orders

**fact_orders**: One row per order
- Order-level aggregation
- Shipping and payment status
- ~50K rows

## Security Architecture

### Current Implementation
```
┌─────────────────────────────────────┐
│  Environment Variables (.env)       │
│  - POSTGRES_PASSWORD                │
│  - AIRFLOW_FERNET_KEY               │
└─────────────────────────────────────┘
                │
                ▼
┌─────────────────────────────────────┐
│  Docker Compose                     │
│  - Injects env vars                 │
│  - Network isolation                │
└─────────────────────────────────────┘
                │
                ▼
┌─────────────────────────────────────┐
│  PostgreSQL                         │
│  - User: ecommerce_user             │
│  - Limited permissions              │
│  - No superuser access              │
└─────────────────────────────────────┘
```

### Production Recommendations
1. **Secrets Management**: AWS Secrets Manager, HashiCorp Vault
2. **Encryption**: 
   - At rest: Database encryption
   - In transit: TLS/SSL
3. **Authentication**: 
   - OAuth for Airflow
   - IAM roles for cloud
4. **Network**: 
   - VPC isolation
   - Security groups
   - Private subnets
5. **Auditing**: 
   - Query logging
   - Access logs
   - Change tracking

## Monitoring & Observability

### Current: Airflow UI
- DAG status
- Task logs
- Execution history
- Resource usage

### Production Additions:

**Metrics**:
- Pipeline execution time
- Data volume processed
- Error rates
- Resource utilization

**Logging**:
- Centralized log aggregation (ELK Stack)
- Structured logging (JSON format)
- Log levels (DEBUG, INFO, WARNING, ERROR)

**Alerting**:
- Pipeline failures → PagerDuty/Slack
- Data quality issues → Email
- Performance degradation → Monitoring dashboard

**Tools**:
- Prometheus + Grafana
- DataDog
- New Relic
- CloudWatch (AWS)

## Cost Optimization

### Current: $0 (Local)
- Open-source tools
- Local compute
- No cloud costs

### Cloud Estimate (AWS):
- RDS PostgreSQL (db.t3.medium): $65/month
- MWAA (Airflow): $300/month (minimum)
- S3 Storage (100GB): $2/month
- Data transfer: $10/month
**Total: ~$377/month**

### Optimization Strategies:
1. **Compute**: Use spot instances, auto-scaling
2. **Storage**: S3 lifecycle policies, data compression
3. **Data Transfer**: VPC endpoints, caching
4. **Processing**: Incremental loads, partition pruning

## Disaster Recovery

### Backup Strategy
1. **Database**: Daily automated backups
2. **Code**: Git version control
3. **Configuration**: Infrastructure as Code

### Recovery Plan
1. **RPO** (Recovery Point Objective): 24 hours
2. **RTO** (Recovery Time Objective): 4 hours
3. **Process**:
   - Restore database from backup
   - Redeploy Docker containers
   - Rerun failed pipelines

## Performance Tuning

### Database Optimization
```sql
-- Indexes on frequently queried columns
CREATE INDEX idx_fact_sales_date ON analytics.fact_sales(date_key);
CREATE INDEX idx_fact_sales_customer ON analytics.fact_sales(customer_key);

-- Partitioning by date
CREATE TABLE fact_sales_2024 PARTITION OF fact_sales
FOR VALUES FROM ('2024-01-01') TO ('2025-01-01');

-- Analyze for query planner
ANALYZE analytics.fact_sales;
```

### dbt Optimization
```yaml
# Incremental models
{{ config(materialized='incremental') }}

# Partitioning
{{ config(partition_by='date') }}

# Clustering
{{ config(cluster_by=['customer_key', 'product_key']) }}
```

### Airflow Optimization
- Use CeleryExecutor for parallelism
- Configure task pools
- Optimize DAG scheduling interval
- Use XCom sparingly

## Conclusion

This architecture balances:
- ✅ Learning value (covers key concepts)
- ✅ Practicality (actually runnable)
- ✅ Scalability (clear growth path)
- ✅ Industry relevance (real-world patterns)

It's not production-scale, but demonstrates production-ready thinking.

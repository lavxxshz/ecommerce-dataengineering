# Power BI Dashboard Guide

## Connection Setup

### Step 1: Install PostgreSQL Connector (if needed)
1. Power BI usually includes PostgreSQL connector
2. If not, install: Npgsql data provider for PostgreSQL

### Step 2: Connect to Database
1. Open Power BI Desktop
2. Click **Get Data** → **More**
3. Search for **PostgreSQL database**
4. Enter connection details:
   - **Server**: `localhost`
   - **Database**: `ecommerce`
   - **Data Connectivity mode**: Import (recommended for small datasets)
5. Click **OK**

### Step 3: Authenticate
- **Database** authentication type
- **User name**: `ecommerce_user`
- **Password**: `change_me_secure_password`
- Click **Connect**

### Step 4: Select Tables
Navigate to **analytics** schema and select:
- ✅ dim_customer
- ✅ dim_product
- ✅ dim_date
- ✅ fact_sales
- ✅ fact_orders

Click **Load**

## Data Model Setup

Power BI should auto-detect relationships, but verify:

### Relationships
1. **fact_sales → dim_customer**: customer_key to customer_key (Many-to-One)
2. **fact_sales → dim_product**: product_key to product_key (Many-to-One)
3. **fact_sales → dim_date**: date_key to date_key (Many-to-One)
4. **fact_orders → dim_customer**: customer_key to customer_key (Many-to-One)
5. **fact_orders → dim_date**: date_key to date_key (Many-to-One)

To check: Click **Model** view (left sidebar) and verify relationship lines

## Dashboard Layout

### Page 1: Executive Summary

**KPI Cards (Top Row)**
1. Total Revenue
```dax
Total Revenue = SUM(fact_sales[revenue])
```

2. Total Profit
```dax
Total Profit = SUM(fact_sales[profit])
```

3. Total Orders
```dax
Total Orders = DISTINCTCOUNT(fact_sales[order_id])
```

4. Total Customers
```dax
Total Customers = DISTINCTCOUNT(fact_sales[customer_key])
```

5. Average Order Value
```dax
Avg Order Value = DIVIDE([Total Revenue], [Total Orders])
```

**Charts**
1. **Line Chart**: Revenue by Month
   - X-axis: dim_date[date] (hierarchy: Year → Month)
   - Y-axis: [Total Revenue]
   - Legend: None

2. **Column Chart**: Revenue by Category
   - X-axis: dim_product[category]
   - Y-axis: [Total Revenue]
   - Sort by: Revenue descending

3. **Donut Chart**: Revenue by Payment Method
   - Legend: fact_orders[payment_method]
   - Values: fact_orders[total_amount]

4. **Map**: Revenue by Country
   - Location: dim_customer[country]
   - Size: [Total Revenue]

**Slicers**
- Date Range (dim_date[date])
- Category (dim_product[category])
- Country (dim_customer[country])

### Page 2: Product Analysis

**Top Charts**
1. **Table**: Top 10 Products
   - Columns: Product Name, Category, Quantity Sold, Revenue, Profit
   - Sort: Revenue descending

2. **Stacked Bar Chart**: Revenue by Category and Subcategory
   - Y-axis: dim_product[category]
   - X-axis: [Total Revenue]
   - Legend: dim_product[subcategory]

3. **Scatter Plot**: Price vs Profit Margin
   - X-axis: dim_product[price]
   - Y-axis: dim_product[profit_margin]
   - Size: fact_sales[quantity] (aggregated)

**Metrics**
- Total Products Sold
```dax
Total Products Sold = SUM(fact_sales[quantity])
```

- Best Performing Category
- Worst Performing Category

### Page 3: Customer Analysis

**KPIs**
1. Total Customers
2. Repeat Customers
```dax
Repeat Customers = 
CALCULATE(
    DISTINCTCOUNT(fact_sales[customer_key]),
    FILTER(
        VALUES(fact_sales[customer_key]),
        CALCULATE(DISTINCTCOUNT(fact_sales[order_id])) > 1
    )
)
```

3. Repeat Customer Rate
```dax
Repeat Rate = DIVIDE([Repeat Customers], [Total Customers])
```

**Charts**
1. **Table**: Top 10 Customers
   - Customer Name, Email, Country, Total Orders, Total Spent

2. **Column Chart**: Customers by Country
   - X-axis: dim_customer[country]
   - Y-axis: DISTINCTCOUNT(dim_customer[customer_key])

3. **Funnel Chart**: Customer Segments
```dax
Customer Segment = 
VAR OrderCount = CALCULATE(DISTINCTCOUNT(fact_sales[order_id]))
RETURN
SWITCH(
    TRUE(),
    OrderCount = 1, "1 Order",
    OrderCount <= 3, "2-3 Orders",
    OrderCount <= 10, "4-10 Orders",
    "10+ Orders"
)
```

4. **Line Chart**: New Customers Over Time
   - X-axis: dim_customer[signup_date]
   - Y-axis: COUNT(dim_customer[customer_key])

### Page 4: Order and Shipping

**KPIs**
1. Average Order Value
2. Average Items per Order
```dax
Avg Items per Order = DIVIDE(SUM(fact_orders[total_items]), [Total Orders])
```

3. Average Delivery Time
```dax
Avg Delivery Days = AVERAGE(fact_orders[days_to_deliver])
```

**Charts**
1. **Pie Chart**: Orders by Status
   - Legend: fact_orders[order_status]
   - Values: COUNT(fact_orders[order_id])

2. **Stacked Column**: Shipping Status Distribution
   - X-axis: dim_date[month_name]
   - Y-axis: COUNT(fact_orders[order_id])
   - Legend: fact_orders[shipping_status]

3. **Gauge**: On-Time Delivery Rate
```dax
On-Time Rate = 
DIVIDE(
    CALCULATE(
        COUNT(fact_orders[order_id]),
        fact_orders[days_to_deliver] <= 7
    ),
    COUNT(fact_orders[order_id])
)
```

4. **Histogram**: Distribution of Delivery Days
   - X-axis: fact_orders[days_to_deliver] (binned)
   - Y-axis: COUNT(fact_orders[order_id])

### Page 5: Time Analysis

**Charts**
1. **Area Chart**: Revenue Trend (Daily)
   - X-axis: dim_date[date]
   - Y-axis: [Total Revenue]

2. **Matrix**: Year over Year Comparison
   - Rows: dim_date[month_name]
   - Columns: dim_date[year]
   - Values: [Total Revenue]

3. **Column Chart**: Weekday vs Weekend
   - X-axis: dim_date[day_name]
   - Y-axis: [Total Revenue]

4. **Line Chart**: Month over Month Growth
```dax
MoM Growth = 
VAR CurrentMonth = [Total Revenue]
VAR PreviousMonth = 
    CALCULATE(
        [Total Revenue],
        DATEADD(dim_date[date], -1, MONTH)
    )
RETURN
DIVIDE(CurrentMonth - PreviousMonth, PreviousMonth)
```

## Custom DAX Measures

### Profitability Measures
```dax
Profit Margin % = DIVIDE([Total Profit], [Total Revenue], 0) * 100

Total Cost = SUM(fact_sales[cost])

ROI = DIVIDE([Total Profit], [Total Cost], 0) * 100
```

### Customer Metrics
```dax
Customer Lifetime Value = 
AVERAGEX(
    VALUES(fact_sales[customer_key]),
    CALCULATE(SUM(fact_sales[revenue]))
)

New Customers = 
CALCULATE(
    DISTINCTCOUNT(dim_customer[customer_key]),
    FILTER(
        dim_customer,
        dim_customer[signup_date] >= MIN(dim_date[date]) &&
        dim_customer[signup_date] <= MAX(dim_date[date])
    )
)
```

### Time Intelligence
```dax
Revenue YTD = 
TOTALYTD([Total Revenue], dim_date[date])

Revenue Previous Year = 
CALCULATE(
    [Total Revenue],
    DATEADD(dim_date[date], -1, YEAR)
)

YoY Growth = 
VAR CurrentYear = [Total Revenue]
VAR PreviousYear = [Revenue Previous Year]
RETURN
DIVIDE(CurrentYear - PreviousYear, PreviousYear)
```

### Product Metrics
```dax
Products Sold = DISTINCTCOUNT(fact_sales[product_key])

Avg Discount % = AVERAGE(fact_sales[discount_percent])

Discounted Sales = 
CALCULATE(
    [Total Revenue],
    fact_sales[discount_percent] > 0
)
```

## Formatting Tips

### Colors
- **Revenue**: Green (#00A170)
- **Profit**: Blue (#118DFF)
- **Cost**: Red (#E74856)
- **Neutral**: Gray (#505050)

### Fonts
- **Title**: Segoe UI Bold, 14pt
- **Values**: Segoe UI Semibold, 28pt
- **Labels**: Segoe UI, 11pt

### Card Formatting
1. Select Card visual
2. Format → Callout value → Font size: 28
3. Format → Category label → On
4. Format → Background → On, Color: Light gray

## Interactions

Configure cross-filtering:
1. Click **Format** → **Edit interactions**
2. For each slicer, set:
   - Most charts: **Filter** (funnel icon)
   - KPI cards: **None** (circle with line)
3. Click **Edit interactions** again to exit

## Refresh Data

### Manual Refresh
- Click **Refresh** in Home ribbon

### Scheduled Refresh (Power BI Service)
1. Publish to Power BI Service
2. Go to Dataset settings
3. Configure gateway (for on-premise PostgreSQL)
4. Set refresh schedule (e.g., daily at 9 AM)

## Performance Optimization

1. **Import vs DirectQuery**: Use Import for better performance
2. **Aggregations**: Pre-aggregate in SQL if possible
3. **Reduce Visuals**: Limit to 15-20 visuals per page
4. **Disable Auto Date/Time**: File → Options → Data Load
5. **Use Measures**: Instead of calculated columns when possible

## Troubleshooting

### Connection Issues
- Verify Docker containers are running: `docker ps`
- Check PostgreSQL is accessible: `docker exec -it ecommerce_postgres psql -U ecommerce_user -d ecommerce`
- Verify port 5432 is not blocked by firewall

### Missing Data
- Check Airflow DAG completed successfully
- Verify data in PostgreSQL:
```sql
SELECT COUNT(*) FROM analytics.fact_sales;
SELECT COUNT(*) FROM analytics.dim_customer;
```

### Slow Performance
- Reduce date range in filters
- Use Import mode instead of DirectQuery
- Simplify complex DAX measures
- Remove unnecessary visuals

## Export and Share

1. **Save file**: `ecommerce_dashboard.pbix`
2. **Export to PDF**: File → Export → PDF
3. **Publish to Power BI Service**: Home → Publish
4. **Share**: In Power BI Service, click Share icon

## Screenshot Checklist

For GitHub/Portfolio:
- [ ] Executive Summary page
- [ ] Product Analysis with filters applied
- [ ] Customer Analysis top customers
- [ ] Time trend charts
- [ ] Full dashboard in presentation mode

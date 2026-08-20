"""
Generate realistic e-commerce data with intentional quality issues
"""
import pandas as pd
import numpy as np
from faker import Faker
from datetime import datetime, timedelta
import random
import os
import logging

logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

fake = Faker()
Faker.seed(42)
random.seed(42)
np.random.seed(42)


class EcommerceDataGenerator:
    def __init__(self, output_dir='data/generated'):
        self.output_dir = output_dir
        os.makedirs(output_dir, exist_ok=True)
        
    def generate_customers(self, n=10000):
        """Generate customer data with quality issues"""
        logger.info(f"Generating {n} customers...")
        
        customers = []
        for i in range(1, n + 1):
            customer = {
                'customer_id': i,
                'first_name': fake.first_name(),
                'last_name': fake.last_name(),
                'email': fake.email() if random.random() > 0.02 else None,  # 2% missing
                'city': fake.city() if random.random() > 0.03 else None,  # 3% missing
                'state': fake.state(),
                'country': fake.country(),
                'signup_date': fake.date_between(start_date='-3y', end_date='today')
            }
            customers.append(customer)
        
        df = pd.DataFrame(customers)
        
        # Introduce duplicates (1% of records)
        n_duplicates = int(n * 0.01)
        duplicates = df.sample(n=n_duplicates).copy()
        df = pd.concat([df, duplicates], ignore_index=True)
        
        # Add some whitespace issues
        df.loc[df.sample(frac=0.02).index, 'first_name'] = df.loc[df.sample(frac=0.02).index, 'first_name'].str.strip() + '  '
        
        df.to_csv(f'{self.output_dir}/customers.csv', index=False)
        logger.info(f"Generated {len(df)} customer records (including {n_duplicates} duplicates)")
        return df
    
    def generate_products(self, n=1000):
        """Generate product data with quality issues"""
        logger.info(f"Generating {n} products...")
        
        categories = {
            'Electronics': ['Smartphones', 'Laptops', 'Tablets', 'Accessories'],
            'Clothing': ['Men', 'Women', 'Kids', 'Accessories'],
            'Home & Kitchen': ['Furniture', 'Appliances', 'Decor', 'Storage'],
            'Books': ['Fiction', 'Non-Fiction', 'Educational', 'Comics'],
            'Sports': ['Equipment', 'Apparel', 'Supplements', 'Accessories']
        }
        
        products = []
        for i in range(1, n + 1):
            category = random.choice(list(categories.keys()))
            subcategory = random.choice(categories[category]) if random.random() > 0.05 else None  # 5% missing
            
            price = round(random.uniform(10, 2000), 2)
            cost = round(price * random.uniform(0.4, 0.8), 2)
            
            # Introduce invalid prices (1%)
            if random.random() < 0.01:
                price = -abs(price)
            
            product = {
                'product_id': i,
                'product_name': fake.catch_phrase() if random.random() > 0.01 else None,  # 1% missing
                'category': category,
                'subcategory': subcategory,
                'price': price,
                'cost': cost,
                'stock_quantity': random.randint(0, 1000) if random.random() > 0.02 else -random.randint(1, 10)  # 2% negative
            }
            products.append(product)
        
        df = pd.DataFrame(products)
        df.to_csv(f'{self.output_dir}/products.csv', index=False)
        logger.info(f"Generated {len(df)} product records")
        return df
    
    def generate_orders(self, customers_df, n=50000):
        """Generate order data with quality issues"""
        logger.info(f"Generating {n} orders...")
        
        valid_customer_ids = customers_df['customer_id'].unique().tolist()
        order_statuses = ['Pending', 'Processing', 'Shipped', 'Delivered', 'Cancelled']
        payment_methods = ['Credit Card', 'Debit Card', 'PayPal', 'Cash on Delivery']
        
        orders = []
        for i in range(1, n + 1):
            # 2% reference non-existent customers
            if random.random() < 0.02:
                customer_id = random.randint(max(valid_customer_ids) + 1, max(valid_customer_ids) + 1000)
            else:
                customer_id = random.choice(valid_customer_ids)
            
            order = {
                'order_id': i,
                'customer_id': customer_id,
                'order_date': fake.date_between(start_date='-2y', end_date='today'),
                'order_status': random.choice(order_statuses),
                'payment_method': random.choice(payment_methods) if random.random() > 0.01 else None,  # 1% missing
                'shipping_address': fake.address() if random.random() > 0.02 else None  # 2% missing
            }
            orders.append(order)
        
        df = pd.DataFrame(orders)
        
        # Introduce duplicate order IDs (0.5%)
        n_duplicates = int(n * 0.005)
        duplicate_ids = df.sample(n=n_duplicates)['order_id'].tolist()
        duplicate_orders = df[df['order_id'].isin(duplicate_ids)].copy()
        df = pd.concat([df, duplicate_orders], ignore_index=True)
        
        df.to_csv(f'{self.output_dir}/orders.csv', index=False)
        logger.info(f"Generated {len(df)} order records")
        return df
    
    def generate_order_items(self, orders_df, products_df, avg_items_per_order=2.5):
        """Generate order items with quality issues"""
        logger.info("Generating order items...")
        
        valid_order_ids = orders_df['order_id'].unique().tolist()
        valid_product_ids = products_df['product_id'].unique().tolist()
        
        order_items = []
        item_id = 1
        
        for order_id in valid_order_ids:
            n_items = max(1, int(np.random.poisson(avg_items_per_order)))
            
            for _ in range(n_items):
                # 1% reference non-existent products
                if random.random() < 0.01:
                    product_id = random.randint(max(valid_product_ids) + 1, max(valid_product_ids) + 1000)
                    unit_price = round(random.uniform(10, 500), 2)
                else:
                    product_id = random.choice(valid_product_ids)
                    unit_price = products_df[products_df['product_id'] == product_id]['price'].values[0]
                
                quantity = random.randint(1, 5)
                # Introduce negative quantities (0.5%)
                if random.random() < 0.005:
                    quantity = -quantity
                
                discount = round(random.uniform(0, 20), 2) if random.random() > 0.7 else 0
                
                order_item = {
                    'order_item_id': item_id,
                    'order_id': order_id,
                    'product_id': product_id,
                    'quantity': quantity,
                    'unit_price': unit_price,
                    'discount': discount
                }
                order_items.append(order_item)
                item_id += 1
        
        df = pd.DataFrame(order_items)
        df.to_csv(f'{self.output_dir}/order_items.csv', index=False)
        logger.info(f"Generated {len(df)} order item records")
        return df
    
    def generate_payments(self, orders_df):
        """Generate payment data with quality issues"""
        logger.info("Generating payments...")
        
        valid_order_ids = orders_df['order_id'].unique().tolist()
        payment_statuses = ['Completed', 'Pending', 'Failed', 'Refunded']
        payment_methods = ['Credit Card', 'Debit Card', 'PayPal', 'Cash on Delivery']
        
        payments = []
        for i, order_id in enumerate(valid_order_ids, 1):
            order_date = orders_df[orders_df['order_id'] == order_id]['order_date'].values[0]
            order_date = pd.to_datetime(order_date)
            
            payment_date = order_date + timedelta(days=random.randint(0, 3))
            
            payment = {
                'payment_id': i,
                'order_id': order_id,
                'payment_date': payment_date.date(),
                'payment_method': random.choice(payment_methods),
                'payment_status': random.choice(payment_statuses),
                'amount': round(random.uniform(20, 5000), 2)
            }
            payments.append(payment)
        
        df = pd.DataFrame(payments)
        df.to_csv(f'{self.output_dir}/payments.csv', index=False)
        logger.info(f"Generated {len(df)} payment records")
        return df
    
    def generate_shipments(self, orders_df):
        """Generate shipment data with quality issues"""
        logger.info("Generating shipments...")
        
        valid_order_ids = orders_df['order_id'].unique().tolist()
        shipping_statuses = ['Not Shipped', 'In Transit', 'Delivered', 'Returned']
        
        shipments = []
        for i, order_id in enumerate(valid_order_ids, 1):
            order_date = orders_df[orders_df['order_id'] == order_id]['order_date'].values[0]
            order_date = pd.to_datetime(order_date)
            
            status = random.choice(shipping_statuses)
            
            if status != 'Not Shipped':
                shipped_date = order_date + timedelta(days=random.randint(1, 5))
            else:
                shipped_date = None
            
            if status == 'Delivered':
                delivered_date = shipped_date + timedelta(days=random.randint(2, 10)) if shipped_date else None
            else:
                delivered_date = None
            
            shipment = {
                'shipment_id': i,
                'order_id': order_id,
                'shipped_date': shipped_date.date() if shipped_date else None,
                'delivered_date': delivered_date.date() if delivered_date else None,
                'shipping_status': status,
                'shipping_city': fake.city() if random.random() > 0.05 else None  # 5% missing
            }
            shipments.append(shipment)
        
        df = pd.DataFrame(shipments)
        df.to_csv(f'{self.output_dir}/shipments.csv', index=False)
        logger.info(f"Generated {len(df)} shipment records")
        return df
    
    def generate_all(self, n_customers=10000, n_products=1000, n_orders=50000):
        """Generate all datasets"""
        logger.info("Starting data generation...")
        
        customers_df = self.generate_customers(n_customers)
        products_df = self.generate_products(n_products)
        orders_df = self.generate_orders(customers_df, n_orders)
        order_items_df = self.generate_order_items(orders_df, products_df)
        payments_df = self.generate_payments(orders_df)
        shipments_df = self.generate_shipments(orders_df)
        
        logger.info("Data generation completed!")
        logger.info(f"Files saved to: {self.output_dir}")


if __name__ == '__main__':
    generator = EcommerceDataGenerator()
    generator.generate_all(n_customers=10000, n_products=1000, n_orders=50000)

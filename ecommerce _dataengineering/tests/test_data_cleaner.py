"""
Unit tests for data cleaner
"""
import pytest
import pandas as pd
import sys
import os

sys.path.append(os.path.join(os.path.dirname(__file__), '..', 'src'))

from transformation.data_cleaner import DataCleaner


def test_clean_customers_removes_duplicates():
    """Test duplicate customer removal"""
    cleaner = DataCleaner()
    
    df = pd.DataFrame({
        'customer_id': [1, 1, 2, 3],
        'first_name': ['John', 'John', 'Jane', 'Bob'],
        'last_name': ['Doe', 'Doe', 'Smith', 'Johnson'],
        'country': ['USA', 'USA', 'UK', 'Canada'],
        'signup_date': ['2024-01-01', '2024-01-01', '2024-01-02', '2024-01-03']
    })
    
    cleaned = cleaner.clean_customers(df)
    
    assert len(cleaned) == 3
    assert cleaned['customer_id'].is_unique


def test_clean_products_fixes_negative_stock():
    """Test negative stock quantity fix"""
    cleaner = DataCleaner()
    
    df = pd.DataFrame({
        'product_id': [1, 2, 3],
        'product_name': ['Product A', 'Product B', 'Product C'],
        'category': ['Electronics', 'Clothing', 'Books'],
        'price': [100, 50, 20],
        'cost': [60, 30, 10],
        'stock_quantity': [100, -50, 200]
    })
    
    cleaned = cleaner.clean_products(df)
    
    assert all(cleaned['stock_quantity'] >= 0)
    assert cleaned[cleaned['product_id'] == 2]['stock_quantity'].values[0] == 50


def test_clean_products_removes_invalid_prices():
    """Test removal of invalid prices"""
    cleaner = DataCleaner()
    
    df = pd.DataFrame({
        'product_id': [1, 2, 3],
        'product_name': ['Product A', 'Product B', 'Product C'],
        'category': ['Electronics', 'Clothing', 'Books'],
        'price': [100, -50, 20],
        'cost': [60, 30, 10],
        'stock_quantity': [100, 50, 200]
    })
    
    cleaned = cleaner.clean_products(df)
    
    assert len(cleaned) == 2
    assert all(cleaned['price'] > 0)

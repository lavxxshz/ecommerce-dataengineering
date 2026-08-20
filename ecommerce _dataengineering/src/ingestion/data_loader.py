"""
Load data from CSV to PostgreSQL raw layer
"""
import pandas as pd
import os
import logging
from sqlalchemy import text
from db_connection import DatabaseConnection

logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)


class DataLoader:
    def __init__(self, data_dir='data/generated'):
        self.data_dir = data_dir
        self.db = DatabaseConnection()
        
        self.table_mappings = {
            'customers': 'raw.customers',
            'products': 'raw.products',
            'orders': 'raw.orders',
            'order_items': 'raw.order_items',
            'payments': 'raw.payments',
            'shipments': 'raw.shipments'
        }
    
    def validate_file(self, filename):
        """Validate file exists and is readable"""
        filepath = os.path.join(self.data_dir, filename)
        
        if not os.path.exists(filepath):
            raise FileNotFoundError(f"File not found: {filepath}")
        
        if not os.path.isfile(filepath):
            raise ValueError(f"Not a valid file: {filepath}")
        
        logger.info(f"File validation passed: {filename}")
        return filepath
    
    def load_csv(self, filename):
        """Load CSV file into DataFrame"""
        try:
            filepath = self.validate_file(filename)
            df = pd.read_csv(filepath)
            logger.info(f"Loaded {len(df)} records from {filename}")
            return df
        except Exception as e:
            logger.error(f"Failed to load {filename}: {e}")
            raise
    
    def get_last_ingestion_timestamp(self, table_name):
        """Get last ingestion timestamp for incremental loading"""
        try:
            with self.db.get_connection() as conn:
                query = f"SELECT MAX(ingestion_timestamp) as max_ts FROM {table_name}"
                result = conn.execute(text(query))
                row = result.fetchone()
                if row and row[0]:
                    logger.info(f"Last ingestion for {table_name}: {row[0]}")
                    return row[0]
                return None
        except Exception as e:
            logger.warning(f"Could not get last ingestion timestamp: {e}")
            return None
    
    def truncate_table(self, table_name):
        """Truncate table before loading (for full refresh)"""
        try:
            with self.db.get_connection() as conn:
                conn.execute(text(f"TRUNCATE TABLE {table_name} CASCADE"))
                logger.info(f"Truncated table: {table_name}")
        except Exception as e:
            logger.error(f"Failed to truncate {table_name}: {e}")
            raise
    
    def load_to_database(self, df, table_name, if_exists='append'):
        """Load DataFrame to PostgreSQL"""
        try:
            engine = self.db.get_engine()
            
            # Add ingestion timestamp
            df['ingestion_timestamp'] = pd.Timestamp.now()
            
            # Extract schema and table
            schema, table = table_name.split('.')
            
            df.to_sql(
                name=table,
                con=engine,
                schema=schema,
                if_exists=if_exists,
                index=False,
                method='multi',
                chunksize=1000
            )
            
            logger.info(f"Loaded {len(df)} records to {table_name}")
            return True
        except Exception as e:
            logger.error(f"Failed to load data to {table_name}: {e}")
            raise
    
    def load_table(self, source_file, target_table, truncate_first=True):
        """Load a single table from CSV to database"""
        logger.info(f"Loading {source_file} -> {target_table}")
        
        try:
            # Load CSV
            df = self.load_csv(source_file)
            
            # Truncate if requested
            if truncate_first:
                self.truncate_table(target_table)
            
            # Load to database
            self.load_to_database(df, target_table, if_exists='append')
            
            logger.info(f"Successfully loaded {source_file} to {target_table}")
            return True
        except Exception as e:
            logger.error(f"Failed to load {source_file}: {e}")
            raise
    
    def load_all(self, truncate_first=True):
        """Load all tables"""
        logger.info("Starting data load process...")
        
        results = {}
        for source, target in self.table_mappings.items():
            filename = f"{source}.csv"
            try:
                self.load_table(filename, target, truncate_first)
                results[source] = 'SUCCESS'
            except Exception as e:
                logger.error(f"Failed to load {source}: {e}")
                results[source] = f'FAILED: {str(e)}'
        
        logger.info("Data load process completed")
        logger.info(f"Results: {results}")
        return results


if __name__ == '__main__':
    loader = DataLoader()
    loader.load_all(truncate_first=True)

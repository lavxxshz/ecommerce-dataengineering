"""
Unit tests for data loader
"""
import pytest
import pandas as pd
import os
import sys

sys.path.append(os.path.join(os.path.dirname(__file__), '..', 'src'))

from ingestion.data_loader import DataLoader


def test_validate_file_exists(tmp_path):
    """Test file validation for existing file"""
    # Create temporary CSV
    test_file = tmp_path / "test.csv"
    test_file.write_text("col1,col2\nval1,val2")
    
    loader = DataLoader(data_dir=str(tmp_path))
    result = loader.validate_file("test.csv")
    
    assert result == str(test_file)


def test_validate_file_not_exists():
    """Test file validation for missing file"""
    loader = DataLoader(data_dir="/nonexistent")
    
    with pytest.raises(FileNotFoundError):
        loader.validate_file("missing.csv")


def test_load_csv(tmp_path):
    """Test CSV loading"""
    # Create temporary CSV
    test_file = tmp_path / "customers.csv"
    test_data = "customer_id,name\n1,John\n2,Jane"
    test_file.write_text(test_data)
    
    loader = DataLoader(data_dir=str(tmp_path))
    df = loader.load_csv("customers.csv")
    
    assert len(df) == 2
    assert 'customer_id' in df.columns
    assert 'name' in df.columns

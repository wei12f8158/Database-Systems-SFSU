#!/usr/bin/env python3
# -*- coding: utf-8 -*-

import sys
import os
sys.path.append(os.path.dirname(os.path.abspath(__file__)))

from models.models import Customer, Product, Category, Order, OrderItem, Review, Payment, Promotion
from orm.migrations import Migrations

def test_orm_functionality():
    print("Starting ORM tests...\n")
    
    # Test basic CRUD operations with simple models
    print("Testing basic CRUD operations...")
    
    # Test Customer operations
    print("Testing Customer operations...")
    try:
        # Create table first with simple schema
        Customer.create_table("customer_simple_test", "id INT AUTO_INCREMENT PRIMARY KEY, name VARCHAR(100), email VARCHAR(100)")
        
        customer = Customer()
        customer.name = "John Doe"
        customer.email = "john@example.com"
        customer.save()
        print("Customer saved successfully")
        
        # Test get
        retrieved_customer = Customer.get("customer_simple_test", 1)
        if retrieved_customer:
            print("Customer retrieved: " + str(retrieved_customer.name))
        
        # Test update
        customer.name = "John Smith"
        customer.save()
        print("Customer updated successfully")
        
    except Exception as e:
        print("Customer test error: " + str(e))
    
    print()
    
    # Test Product operations
    print("Testing Product operations...")
    try:
        # Create table first with simple schema
        Product.create_table("product_simple_test", "id INT AUTO_INCREMENT PRIMARY KEY, name VARCHAR(255), price DECIMAL(10,2)")
        
        product = Product()
        product.name = "Test Product"
        product.price = 29.99
        product.save()
        print("Product saved successfully")
        
        # Test get_all
        products = Product.get_all("product_simple_test")
        print("Total products: " + str(len(products)))
        
    except Exception as e:
        print("Product test error: " + str(e))
    
    print()
    
    # Test Category operations
    print("Testing Category operations...")
    try:
        # Create table first with simple schema
        Category.create_table("category_simple_test", "id INT AUTO_INCREMENT PRIMARY KEY, name VARCHAR(100)")
        
        category = Category()
        category.name = "Electronics"
        category.save()
        print("Category saved successfully")
        
    except Exception as e:
        print("Category test error: " + str(e))
    
    print()
    
    # Test query builder methods
    print("Testing query builder methods...")
    try:
        where_clause = Customer.where(name="John Doe", email="john@example.com")
        print("WHERE clause: " + str(where_clause))
        
        group_clause = Customer.group_by("name", "email")
        print("GROUP BY clause: " + str(group_clause))
        
        having_clause = Customer.having(count="orders", condition="> 5")
        print("HAVING clause: " + str(having_clause))
        
    except Exception as e:
        print("Query builder test error: " + str(e))
    
    print()
    
    # Test Migration operations
    print("Testing Migration operations...")
    try:
        migration_manager = Migrations()
        
        # Test create table
        migration_manager.create_table("test_migration_simple", {
            "id": "INT AUTO_INCREMENT PRIMARY KEY",
            "name": "VARCHAR(100) NOT NULL",
            "created_at": "TIMESTAMP DEFAULT CURRENT_TIMESTAMP"
        })
        print("Test table created successfully via migration")
        
        # Test add column
        migration_manager.add_column("test_migration_simple", "description", "TEXT")
        print("Column added successfully via migration")
        
        # Test rename column
        migration_manager.rename_column("test_migration_simple", "description", "desc")
        print("Column renamed successfully via migration")
        
        # Test change column type
        migration_manager.change_column_type("test_migration_simple", "desc", "VARCHAR(255)")
        print("Column type changed successfully via migration")
        
        # Test add constraint
        migration_manager.add_constraint("test_migration_simple", "UNIQUE", "name", "unique_name")
        print("Constraint added successfully via migration")
        
        # Test rename table
        migration_manager.rename_table("test_migration_simple", "test_migration_simple_renamed")
        print("Table renamed successfully via migration")
        
    except Exception as e:
        print("Migration test error: " + str(e))
    
    print()
    
    # Test model-specific methods
    print("Testing model-specific methods...")
    try:
        # Test Product methods
        product = Product()
        product.stock_quantity = 10
        print("Product in stock: " + str(product.is_in_stock()))
        
        # Test Customer methods
        customer = Customer()
        print("Customer total orders: " + str(customer.get_total_orders()))
        
        # Test Category methods
        category = Category()
        print("Category product count: " + str(category.get_product_count()))
        
    except Exception as e:
        print("Model methods test error: " + str(e))
    
    print("\nAll tests completed!")

if __name__ == "__main__":
    test_orm_functionality()

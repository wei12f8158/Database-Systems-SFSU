# test.py
#
# This file is meant for testing the functionality of the models you define in models.py.
# Use it as a sandbox to manually verify that your model classes and their methods work correctly.
#
# Suggested tests include:
#   - Creating, updating, and deleting records
#   - Querying and retrieving data
#   - Retrieving data using filters such as having and where
#   - Applying group_by and order_by for data retrieved
#   - Testing relationships between models (e.g., foreign keys, joins)
#   - OPTIONAL AND EXTRA CREDIT ONLY: test your migrations properly
#
# Guidelines:
#   - Import your model classes from models.py
#   - Use the database connector provided (e.g., from db.py) to connect to your test database
#   - Clean up test data between runs if needed
#
# NOTE: This is not a formal unit test file. You are encouraged to add and run meaningful tests
# here as you build your ORM functionality.

from models.models import *
from orm.migrations import Migrations

"""
Testing the ecommerce ORM models.
These tests verify basic CRUD operations and model functionality.
"""

def test_customer_operations():
    """Test customer model operations."""
    print("Testing Customer operations...")
    
    # Create a new customer
    customer = Customer(
        name="John Doe",
        email="john@example.com",
        phone="555-1234",
        address="123 Main St, City, State"
    )
    
    # Test save operation
    if customer.save():
        print("Customer saved with ID: " + str(customer.id))
    else:
        print("Failed to save customer")
        return
    
    # Test get operation
    retrieved_customer = Customer.get("customer", customer.id)
    if retrieved_customer:
        print("Retrieved customer: " + str(retrieved_customer.name))
    else:
        print("Failed to retrieve customer")
    
    # Test update operation
    customer.phone = "555-5678"
    if customer.save():
        print("Customer updated successfully")
    
    # Test query operation
    customers = Customer.query(email="john@example.com")
    print("Found " + str(len(customers)) + " customers with email john@example.com")

def test_product_operations():
    """Test product model operations."""
    print("\nTesting Product operations...")
    
    # Create a new product
    product = Product(
        name="Test Product",
        description="A test product for ORM testing",
        price=29.99,
        stock_quantity=100
    )
    
    # Test save operation
    if product.save():
        print("Product saved with ID: " + str(product.id))
    else:
        print("Failed to save product")
        return
    
    # Test stock operations
    print("Product in stock: " + str(product.is_in_stock()))
    product.update_stock(-10)
    print("Updated stock quantity: " + str(product.stock_quantity))
    
    # Test get all products
    products = Product.get_all()
    print("Total products in database: " + str(len(products)))

def test_order_operations():
    """Test order model operations."""
    print("\nTesting Order operations...")
    
    # Create a new order
    order = Order(
        customer_id=1,  # Assuming customer with ID 1 exists
        total_amount=99.99,
        status="pending",
        shipping_address="456 Oak Ave, City, State"
    )
    
    # Test save operation
    if order.save():
        print("Order saved with ID: " + str(order.id))
    else:
        print("Failed to save order")
        return
    
    # Test status update
    order.update_status("processing")
    print("Order status updated to: " + str(order.status))
    
    # Test query by status
    pending_orders = Order.query(status="processing")
    print("Found " + str(len(pending_orders)) + " processing orders")

def test_review_operations():
    """Test review model operations."""
    print("\nTesting Review operations...")
    
    # Create a new review
    review = Review(
        product_id=1,  # Assuming product with ID 1 exists
        customer_id=1,  # Assuming customer with ID 1 exists
        rating=5,
        comment="Great product! Highly recommended."
    )
    
    # Test save operation
    if review.save():
        print("Review saved with ID: " + str(review.id))
    else:
        print("Failed to save review")
        return
    
    # Test approval
    review.approve()
    print("Review approved: " + str(review.is_approved))
    
    # Test query by rating
    high_rated_reviews = Review.query(rating=5)
    print("Found " + str(len(high_rated_reviews)) + " 5-star reviews")

def test_payment_operations():
    """Test payment model operations."""
    print("\nTesting Payment operations...")
    
    # Create a new payment
    payment = Payment(
        order_id=1,  # Assuming order with ID 1 exists
        amount=99.99,
        payment_method="credit_card",
        status="pending"
    )
    
    # Test save operation
    if payment.save():
        print("Payment saved with ID: " + str(payment.id))
    else:
        print("Failed to save payment")
        return
    
    # Test payment processing
    payment.process_payment()
    print("Payment status: " + str(payment.status))

def test_category_operations():
    """Test category model operations."""
    print("\nTesting Category operations...")
    
    # Create a new category
    category = Category(
        name="Electronics",
        description="Electronic devices and gadgets"
    )
    
    # Test save operation
    if category.save():
        print("Category saved with ID: " + str(category.id))
    else:
        print("Failed to save category")
        return
    
    # Test get all categories
    categories = Category.get_all()
    print("Total categories: " + str(len(categories)))

def test_promotion_operations():
    """Test promotion model operations."""
    print("\nTesting Promotion operations...")
    
    # Create a new promotion
    promotion = Promotion(
        name="Summer Sale",
        description="20% off all items",
        discount_percent=20.0,
        minimum_order_amount=50.0
    )
    
    # Test save operation
    if promotion.save():
        print("Promotion saved with ID: " + str(promotion.id))
    else:
        print("Failed to save promotion")
        return
    
    # Test validity check
    print("Promotion valid: " + str(promotion.is_valid()))

def test_migrations():
    """Test migration operations (extra credit)."""
    print("\nTesting Migration operations...")
    
    # Test creating a table via migration
    schema = """
        id INTEGER PRIMARY KEY,
        name VARCHAR(100) NOT NULL,
        created_at DATE
    """
    
    if Migrations.create_table("test_table", schema):
        print("Test table created successfully via migration")
    else:
        print("Failed to create test table via migration")
    
    # Test adding a column
    if Migrations.add_column("test_table", "description", "VARCHAR(255)"):
        print("Column added successfully via migration")
    else:
        print("Failed to add column via migration")

def test_where_conditions():
    """Test WHERE clause generation."""
    print("\nTesting WHERE conditions...")
    
    # Test where clause generation
    where_clause = Customer.where(name="John Doe", email="john@example.com")
    print("WHERE clause: " + str(where_clause))
    
    # Test group by
    group_clause = Customer.group_by("name", "email")
    print("GROUP BY clause: " + str(group_clause))
    
    # Test having
    having_clause = Customer.having(count="orders", condition="> 5")
    print("HAVING clause: " + str(having_clause))

def main():
    """Run all tests."""
    print("Starting ORM tests...\n")
    
    try:
        # Test basic operations
        test_customer_operations()
        test_product_operations()
        test_order_operations()
        test_review_operations()
        test_payment_operations()
        test_category_operations()
        test_promotion_operations()
        
        # Test query conditions
        test_where_conditions()
        
        # Test migrations (extra credit)
        test_migrations()
        
        print("\nAll tests completed!")
        
    except Exception as e:
        print("Test error: " + str(e))

if __name__ == "__main__":
    main()

# models.py
#
# This file is where you define your ORM models. Models represent tables in the database,
# and each instance of a model corresponds to a row in that table.
#
# Models should inherit from the `Base` class, which provides methods for interacting with the database,
# such as saving records, querying, and deleting.
#
# In this file, you will:
#   - Define your own models, from your database schema in this project, by subclassing the `Base` class.
#   - Use `Column` objects to define columns and their types (e.g., `Integer`, `String`).
#   - Add attributes to each model class to represent columns in the corresponding database table.
#   - Define additional methods in the models as necessary for specific functionality (e.g., custom queries,
#     business logic, etc.).
#
#
# Students should implement their own models, specifying the columns using `Column` and selecting the appropriate
# `types` for each column, such as `Integer`, `String`, `Boolean`, etc.
#
# Below you can find two models examples that demonstrate the usage of the base class

from orm.columns import Column
from orm.datatypes import Integer, String, Boolean, Float, Date, Decimal, Text
from orm.base import Base

class Customer(Base):
    """Customer model for ecommerce database."""
    
    id = Column(Integer, primary_key=True)
    name = Column(String(100), nullable=False)
    email = Column(String(100), unique=True, nullable=False)
    phone = Column(String(20))
    address = Column(String(255))
    created_at = Column(Date)
    is_active = Column(Boolean, default=True)

    def __init__(self, **kwargs):
        super().__init__(**kwargs)
        self.name = kwargs.get('name')
        self.email = kwargs.get('email')
        self.phone = kwargs.get('phone')
        self.address = kwargs.get('address')
        self.created_at = kwargs.get('created_at')
        self.is_active = kwargs.get('is_active', True)

    def get_total_orders(self):
        """Get total number of orders for this customer."""
        # This would need to be implemented with actual order relationship
        return 0

    @classmethod
    def descriptor(cls):
        return cls.__name__.lower()

class Product(Base):
    """Product model for ecommerce database."""
    
    id = Column(Integer, primary_key=True)
    name = Column(String(255), nullable=False)
    description = Column(Text)
    price = Column(Decimal(10,2), nullable=False)
    stock_quantity = Column(Integer, default=0)
    category_id = Column(Integer, foreign_key='Category(id)')
    created_at = Column(Date)
    is_active = Column(Boolean, default=True)

    def __init__(self, **kwargs):
        super().__init__(**kwargs)
        self.name = kwargs.get('name')
        self.description = kwargs.get('description')
        self.price = kwargs.get('price')
        self.stock_quantity = kwargs.get('stock_quantity', 0)
        self.category_id = kwargs.get('category_id')
        self.created_at = kwargs.get('created_at')
        self.is_active = kwargs.get('is_active', True)

    def is_in_stock(self):
        """Check if product is in stock."""
        return self.stock_quantity > 0

    def update_stock(self, quantity):
        """Update stock quantity."""
        self.stock_quantity += quantity
        self.save()

    @classmethod
    def descriptor(cls):
        return cls.__name__.lower()

class Category(Base):
    """Category model for organizing products."""
    
    id = Column(Integer, primary_key=True)
    name = Column(String(100), nullable=False)
    description = Column(String(255))
    parent_id = Column(Integer, foreign_key='Category(id)')
    is_active = Column(Boolean, default=True)

    def __init__(self, **kwargs):
        super().__init__(**kwargs)
        self.name = kwargs.get('name')
        self.description = kwargs.get('description')
        self.parent_id = kwargs.get('parent_id')
        self.is_active = kwargs.get('is_active', True)

    def get_product_count(self):
        """Get number of products in this category."""
        # Would need to implement relationship query
        return 0

    @classmethod
    def descriptor(cls):
        return cls.__name__.lower()

class Order(Base):
    """Order model for customer orders."""
    
    id = Column(Integer, primary_key=True)
    customer_id = Column(Integer, foreign_key='Customer(id)', nullable=False)
    order_date = Column(Date, nullable=False)
    total_amount = Column(Decimal(10,2), nullable=False)
    status = Column(String(50), default='pending')
    shipping_address = Column(String(255))
    payment_method = Column(String(50))

    def __init__(self, **kwargs):
        super().__init__(**kwargs)
        self.customer_id = kwargs.get('customer_id')
        self.order_date = kwargs.get('order_date')
        self.total_amount = kwargs.get('total_amount')
        self.status = kwargs.get('status', 'pending')
        self.shipping_address = kwargs.get('shipping_address')
        self.payment_method = kwargs.get('payment_method')

    def update_status(self, new_status):
        """Update order status."""
        self.status = new_status
        self.save()

    def calculate_total(self):
        """Calculate total amount from order items."""
        # Would need to implement relationship query
        return self.total_amount

    @classmethod
    def descriptor(cls):
        return cls.__name__.lower()

class OrderItem(Base):
    """OrderItem model for individual items in orders."""
    
    id = Column(Integer, primary_key=True)
    order_id = Column(Integer, foreign_key='Order(id)', nullable=False)
    product_id = Column(Integer, foreign_key='Product(id)', nullable=False)
    quantity = Column(Integer, nullable=False)
    unit_price = Column(Decimal(10,2), nullable=False)
    subtotal = Column(Decimal(10,2), nullable=False)

    def __init__(self, **kwargs):
        super().__init__(**kwargs)
        self.order_id = kwargs.get('order_id')
        self.product_id = kwargs.get('product_id')
        self.quantity = kwargs.get('quantity')
        self.unit_price = kwargs.get('unit_price')
        self.subtotal = kwargs.get('subtotal')

    def calculate_subtotal(self):
        """Calculate subtotal for this item."""
        self.subtotal = self.quantity * self.unit_price
        return self.subtotal

    @classmethod
    def descriptor(cls):
        return cls.__name__.lower()

class Review(Base):
    """Review model for product reviews."""
    
    id = Column(Integer, primary_key=True)
    product_id = Column(Integer, foreign_key='Product(id)', nullable=False)
    customer_id = Column(Integer, foreign_key='Customer(id)', nullable=False)
    rating = Column(Integer, nullable=False)
    comment = Column(Text)
    review_date = Column(Date)
    is_approved = Column(Boolean, default=False)

    def __init__(self, **kwargs):
        super().__init__(**kwargs)
        self.product_id = kwargs.get('product_id')
        self.customer_id = kwargs.get('customer_id')
        self.rating = kwargs.get('rating')
        self.comment = kwargs.get('comment')
        self.review_date = kwargs.get('review_date')
        self.is_approved = kwargs.get('is_approved', False)

    def approve(self):
        """Approve the review."""
        self.is_approved = True
        self.save()

    @classmethod
    def descriptor(cls):
        return cls.__name__.lower()

class Payment(Base):
    """Payment model for order payments."""
    
    id = Column(Integer, primary_key=True)
    order_id = Column(Integer, foreign_key='Order(id)', nullable=False)
    amount = Column(Decimal(10,2), nullable=False)
    payment_method = Column(String(50), nullable=False)
    payment_date = Column(Date)
    status = Column(String(50), default='pending')
    transaction_id = Column(String(100))

    def __init__(self, **kwargs):
        super().__init__(**kwargs)
        self.order_id = kwargs.get('order_id')
        self.amount = kwargs.get('amount')
        self.payment_method = kwargs.get('payment_method')
        self.payment_date = kwargs.get('payment_date')
        self.status = kwargs.get('status', 'pending')
        self.transaction_id = kwargs.get('transaction_id')

    def process_payment(self):
        """Process the payment."""
        self.status = 'completed'
        self.payment_date = 'CURDATE()'  # Would need proper date handling
        self.save()

    @classmethod
    def descriptor(cls):
        return cls.__name__.lower()

class Promotion(Base):
    """Promotion model for discounts and offers."""
    
    id = Column(Integer, primary_key=True)
    name = Column(String(100), nullable=False)
    description = Column(String(255))
    discount_percent = Column(Decimal(5,2), nullable=False)
    start_date = Column(Date)
    end_date = Column(Date)
    is_active = Column(Boolean, default=True)
    minimum_order_amount = Column(Decimal(10,2), default=0)

    def __init__(self, **kwargs):
        super().__init__(**kwargs)
        self.name = kwargs.get('name')
        self.description = kwargs.get('description')
        self.discount_percent = kwargs.get('discount_percent')
        self.start_date = kwargs.get('start_date')
        self.end_date = kwargs.get('end_date')
        self.is_active = kwargs.get('is_active', True)
        self.minimum_order_amount = kwargs.get('minimum_order_amount', 0)

    def is_valid(self):
        """Check if promotion is currently valid."""
        # Would need proper date comparison logic
        return self.is_active

    @classmethod
    def descriptor(cls):
        return cls.__name__.lower()







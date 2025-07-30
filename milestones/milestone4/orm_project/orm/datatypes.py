# datatypes.py
#
# This file defines the data types used in the ORM framework. Each class represents
# a specific column type that can be used in the database schema. These types
# are then used by the ORM's base class to define columns in database tables.
#
# The `Column` class in the ORM will reference these data types to configure the
# column's behavior, such as validating values, determining the SQL representation,
# and enforcing constraints.
#
# For example,
#   - The `Integer` class represents an INTEGER column type in SQL.
#   - The `String` class represents a TEXT column type with an optional length constraint.
#   - The `Boolean` class represents a BOOLEAN column type.
#
# Students should implement the missing methods for each type (e.g., `get_sql`, `validate`)
# to ensure proper integration with the ORM and the generation of valid SQL queries.
#
# Example usage in the ORM base class:
#
#   class User:
#       id = Column(Integer, primary_key=True)   # An INTEGER primary key column
#       name = Column(String(255), nullable=False)  # A TEXT column with a length of 255, not nullable
#       is_active = Column(Boolean, default=True)  # A BOOLEAN column with a default value of True
#       created_at = Column(Date)  # A DATE column
#
#   This would represent a "User" table with columns: "id", "name", "is_active", and "created_at".
#   The ORM will use the data types (Integer, String, Boolean, Date) to validate values and generate
#   SQL queries when interacting with the database.

class Integer:
    def __init__(self, type="INTEGER"):
        self.type = type

    def validate(self):
        # Basic validation - check if it's a valid integer type
        valid_types = ["INTEGER", "INT", "BIGINT", "SMALLINT", "TINYINT"]
        return self.type.upper() in valid_types

    def get_sql(self):
        # Return SQL representation
        return self.type.upper()

class String:
    def __init__(self, type='TEXT', length=None):
        # Handle case where first argument is a length (e.g., String(100))
        if isinstance(type, int):
            self.length = type
            self.type = 'VARCHAR'
        else:
            self.type = type
            self.length = length

    def validate_length(self):
        # Check if length is valid (positive integer, reasonable max)
        if self.length is None:
            return True
        return isinstance(self.length, int) and 0 < self.length <= 65535

    def get_sql(self):
        # Generate SQL with length if specified
        if self.length and self.type.upper() in ['VARCHAR', 'CHAR']:
            return self.type.upper() + "(" + str(self.length) + ")"
        return self.type.upper()

class Float:
    def __init__(self, type='FLOAT'):
        self.type = type

    def validate(self):
        # Check if it's a valid float type
        valid_types = ["FLOAT", "DOUBLE", "DECIMAL", "REAL"]
        return self.type.upper() in valid_types

    def get_sql(self):
        return self.type.upper()

class Boolean:
    def __init__(self):
        self.type = "BOOLEAN"

    def validate(self):
        # Boolean validation - should only allow True, False, or None
        return True  # Always valid since it's just a type definition

    def get_sql(self):
        return "BOOLEAN"

class Date:
    def __init__(self, type='DATE'):
        self.type = type

    def validate(self):
        # Check if it's a valid date type
        valid_types = ["DATE", "DATETIME", "TIMESTAMP", "TIME"]
        return self.type.upper() in valid_types

    def get_sql(self):
        return self.type.upper()

class Blob:
    def __init__(self):
        self.type = "BLOB"

    def validate(self):
        # BLOB validation - always valid for binary data
        return True

    def get_sql(self):
        return "BLOB"

class Decimal:
    def __init__(self, precision=10, scale=2):
        self.precision = precision
        self.scale = scale

    def validate(self):
        # Check if precision and scale are valid
        return 0 < self.precision <= 65 and 0 <= self.scale <= self.precision

    def get_sql(self):
        return "DECIMAL(" + str(self.precision) + "," + str(self.scale) + ")"

class Text:
    def __init__(self, type='TEXT'):
        self.type = type

    def validate(self):
        # Check if it's a valid text type
        valid_types = ["TEXT", "LONGTEXT", "MEDIUMTEXT", "TINYTEXT"]
        return self.type.upper() in valid_types

    def get_sql(self):
        return self.type.upper()

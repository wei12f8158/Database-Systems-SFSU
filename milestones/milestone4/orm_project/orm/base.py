# base.py
#
# This file defines the `Base` class, which serves as the foundation for all ORM models.
# The `Base` class provides essential methods for interacting with the database, such as:
#   - `save()`: Insert or update the current model instance in the database.
#   - `_insert()`: Insert the current instance into the database (private method).
#   - `_update()`: Update the current instance in the database (private method).
#   - `get()`: Retrieve a record by its ID.
#   - `delete()`: Delete a record by its ID.
#   - `get_all()`: Retrieve all records of the model from the database.
#   - `query()`: Query records based on filter conditions.
#   - `create_table()`: Create a table in the database based on the model's schema.
#   - `create_schema()`: Generate the schema for the model in the database.
#   - `join()`: Join multiple models together for data retrieval.
#   - `where()`: Add WHERE conditions to queries.
#   - `having()`: Add HAVING conditions to queries.
#   - `group_by()`: Add GROUP BY clauses to queries.
#
# Connection management is critical. Every method interacting with the database must:
#   - Open a new connection and cursor at the start of the operation.
#   - Close the cursor and connection after the operation is complete,
#     whether the operation is successful or not, to avoid memory leaks.
#   - Transactions must be committed on success, and rolled back on failure.
#
# Students should implement proper connection management in each method, including:
#   - Using `try`, `except`, and `finally` to ensure the connection and cursor are always closed.
#   - Handling potential exceptions during database operations and performing rollbacks if needed.
#
# Example usage of the Base class:
#
#   class User(Base):
#       def __init__(self, **kwargs):
#           super().__init__(**kwargs)
#           self.name = kwargs.get('name')
#           self.email = kwargs.get('email')
#
#   # Using the `User` model:
#   user = User(name='Alice', email='alice@example.com')
#   user.save()  # Insert or update the user record in the database.
#
#   # Example of using WHERE condition:
#   where_condition = User.where(name="Alice", age=25)
#   query = f"SELECT * FROM users {where_condition}"
#   print(query)  # Output: SELECT * FROM users WHERE name = 'Alice' AND age = 25
#
#   # Example of using GROUP BY:
#   group_by_condition = User.group_by('name')
#   query = f"SELECT name, COUNT(*) FROM users {group_by_condition} HAVING COUNT(*) > 5"
#   print(query)  # Output: SELECT name, COUNT(*) FROM users GROUP BY name HAVING COUNT(*) > 5
#
#   # Example of using HAVING condition:
#   having_condition = User.having(count="orders", condition="> 5")
#   query = f"SELECT * FROM users {having_condition}"
#   print(query)  # Output: SELECT * FROM users HAVING COUNT(orders) > 5
#
# The `Base` class is meant to be subclassed, and any model that extends `Base` will automatically
# inherit the methods for database interaction.


from .dbconnectors import MySQL
from .columns import Column


class Base:
    def __init__(self, **kwargs):
        """Initialize model instance with attributes."""
        self._db = MySQL() # instance of MySQL connector
        for key, value in kwargs.items():
            setattr(self, key, value)

    def save(self):
        """Insert or update the record in the database."""
        if hasattr(self, 'id') and self.id is not None and not hasattr(self.id, 'get_sql'):
            return self._update()
        else:
            return self._insert()

    def _insert(self):
        """Insert the current instance into the database."""
        conn = None
        cursor = None
        try:
            conn, cursor = self._db.get_db_connection()
            
            # Get table name from class
            table_name = self.__class__.__name__.lower()
            
            # Get attributes (skip private ones, Column objects, class attributes, None values, and id when None)
            attrs = {}
            for k, v in self.__dict__.items():
                if (not k.startswith('_') and 
                    k != '_db' and 
                    not hasattr(v, 'get_sql') and
                    not isinstance(v, type) and
                    v is not None and
                    not (k == 'id' and v is None)):
                    attrs[k] = v
            
            if not attrs:
                return False
                
            columns = ', '.join(attrs.keys())
            placeholders = ', '.join(['%s'] * len(attrs))
            values = list(attrs.values())
            
            query = "INSERT INTO " + table_name + " (" + columns + ") VALUES (" + placeholders + ")"
            cursor.execute(query, values)
            
            # Get the inserted ID
            self.id = cursor.lastrowid
            conn.commit()
            return True
            
        except Exception as e:
            if conn:
                conn.rollback()
            print("Insert error: " + str(e))
            return False
        finally:
            if cursor:
                cursor.close()
            if conn:
                conn.close()

    def _update(self):
        """Update the current instance in the database."""
        conn = None
        cursor = None
        try:
            conn, cursor = self._db.get_db_connection()
            
            table_name = self.__class__.__name__.lower()
            
            # Get attributes to update (skip private ones, id, Column objects, and class attributes)
            attrs = {}
            for k, v in self.__dict__.items():
                if (not k.startswith('_') and 
                    k != '_db' and 
                    k != 'id' and 
                    not hasattr(v, 'get_sql') and
                    not isinstance(v, type)):
                    attrs[k] = v
            
            if not attrs:
                return False
                
            set_clause = ', '.join([k + " = %s" for k in attrs.keys()])
            values = list(attrs.values()) + [self.id]
            
            query = "UPDATE " + table_name + " SET " + set_clause + " WHERE id = %s"
            cursor.execute(query, values)
            
            conn.commit()
            return cursor.rowcount > 0
            
        except Exception as e:
            if conn:
                conn.rollback()
            print("Update error: " + str(e))
            return False
        finally:
            if cursor:
                cursor.close()
            if conn:
                conn.close()

    @classmethod
    def get(cls, table, id):
        """Retrieve a record from the database by its ID."""
        conn = None
        cursor = None
        try:
            db = MySQL()
            conn, cursor = db.get_db_connection()
            
            query = "SELECT * FROM " + table + " WHERE id = %s"
            cursor.execute(query, (id,))
            result = cursor.fetchone()
            
            if result:
                # Create instance with result data
                instance = cls()
                # Map column names to values (assuming cursor.description exists)
                if cursor.description:
                    for i, column in enumerate(cursor.description):
                        setattr(instance, column[0], result[i])
                return instance
            return None
            
        except Exception as e:
            print("Get error: " + str(e))
            return None
        finally:
            if cursor:
                cursor.close()
            if conn:
                conn.close()

    @classmethod
    def delete(cls, table, id):
        """Delete a record from the database by its ID."""
        conn = None
        cursor = None
        try:
            db = MySQL()
            conn, cursor = db.get_db_connection()
            
            query = "DELETE FROM " + table + " WHERE id = %s"
            cursor.execute(query, (id,))
            
            conn.commit()
            return cursor.rowcount > 0
            
        except Exception as e:
            if conn:
                conn.rollback()
            print("Delete error: " + str(e))
            return False
        finally:
            if cursor:
                cursor.close()
            if conn:
                conn.close()

    @classmethod
    def get_all(cls, table=None):
        """Retrieve all records of this model from the database."""
        conn = None
        cursor = None
        try:
            db = MySQL()
            conn, cursor = db.get_db_connection()
            
            if not table:
                table = cls.__name__.lower()
                
            query = "SELECT * FROM " + table
            cursor.execute(query)
            results = cursor.fetchall()
            
            instances = []
            if cursor.description:
                for row in results:
                    instance = cls()
                    for i, column in enumerate(cursor.description):
                        setattr(instance, column[0], row[i])
                    instances.append(instance)
                    
            return instances
            
        except Exception as e:
            print("Get all error: " + str(e))
            return []
        finally:
            if cursor:
                cursor.close()
            if conn:
                conn.close()

    @classmethod
    def query(cls, **filters):
        """Query records based on filters."""
        conn = None
        cursor = None
        try:
            db = MySQL()
            conn, cursor = db.get_db_connection()
            
            table = cls.__name__.lower()
            
            if not filters:
                return cls.get_all(table)
                
            # Build WHERE clause
            where_parts = []
            values = []
            for key, value in filters.items():
                where_parts.append(f"{key} = %s")
                values.append(value)
                
            where_clause = " AND ".join(where_parts)
            query = "SELECT * FROM " + table + " WHERE " + where_clause
            
            cursor.execute(query, values)
            results = cursor.fetchall()
            
            instances = []
            if cursor.description:
                for row in results:
                    instance = cls()
                    for i, column in enumerate(cursor.description):
                        setattr(instance, column[0], row[i])
                    instances.append(instance)
                    
            return instances
            
        except Exception as e:
            print("Query error: " + str(e))
            return []
        finally:
            if cursor:
                cursor.close()
            if conn:
                conn.close()

    @classmethod
    def create_table(cls, table_name, schema=None):
        """Create a table for an existing schema."""
        conn = None
        cursor = None
        try:
            db = MySQL()
            conn, cursor = db.get_db_connection()
            
            if not schema:
                # Generate schema from class attributes
                schema_parts = []
                for attr_name, attr_value in cls.__dict__.items():
                    if isinstance(attr_value, Column):
                        schema_parts.append(attr_name + " " + attr_value.get_sql())
                schema = ", ".join(schema_parts)
            
            query = "CREATE TABLE IF NOT EXISTS " + table_name + " (" + schema + ")"
            cursor.execute(query)
            
            conn.commit()
            return True
            
        except Exception as e:
            if conn:
                conn.rollback()
            print("Create table error: " + str(e))
            return False
        finally:
            if cursor:
                cursor.close()
            if conn:
                conn.close()

    @classmethod
    def create_schema(cls, descriptor=None):
        """Generate the schema for the model in the database."""
        conn = None
        cursor = None
        try:
            db = MySQL()
            conn, cursor = db.get_db_connection()
            
            schema_name = descriptor or "ecommerce_db"
            query = "CREATE SCHEMA IF NOT EXISTS " + schema_name
            cursor.execute(query)
            
            conn.commit()
            return True
            
        except Exception as e:
            if conn:
                conn.rollback()
            print("Create schema error: " + str(e))
            return False
        finally:
            if cursor:
                cursor.close()
            if conn:
                conn.close()

    @classmethod
    def join(cls, models):
        """Join multiple models to organize your data."""
        conn = None
        cursor = None
        try:
            db = MySQL()
            conn, cursor = db.get_db_connection()
            
            # Simple join implementation - can be extended
            table = cls.__name__.lower()
            query = "SELECT * FROM " + table
            
            cursor.execute(query)
            results = cursor.fetchall()
            
            instances = []
            if cursor.description:
                for row in results:
                    instance = cls()
                    for i, column in enumerate(cursor.description):
                        setattr(instance, column[0], row[i])
                    instances.append(instance)
                    
            return instances
            
        except Exception as e:
            print("Join error: " + str(e))
            return []
        finally:
            if cursor:
                cursor.close()
            if conn:
                conn.close()

    @classmethod
    def where(cls, **conditions):
        """Add WHERE conditions to a query."""
        if not conditions:
            return ""
            
        where_parts = []
        for key, value in conditions.items():
            if isinstance(value, str):
                where_parts.append(key + " = '" + value + "'")
            else:
                where_parts.append(key + " = " + str(value))
                
        return "WHERE " + " AND ".join(where_parts)

    @classmethod
    def having(cls, **conditions):
        """Add HAVING conditions to a query."""
        if not conditions:
            return ""
            
        having_parts = []
        for key, value in conditions.items():
            if isinstance(value, str):
                having_parts.append(key + " = '" + value + "'")
            else:
                having_parts.append(key + " = " + str(value))
                
        return "HAVING " + " AND ".join(having_parts)

    @classmethod
    def group_by(cls, *columns):
        """Add GROUP BY clauses to a query."""
        if not columns:
            return ""
            
        return "GROUP BY " + ", ".join(columns)

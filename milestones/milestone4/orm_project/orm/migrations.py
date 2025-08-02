# EXTRA CREDIT AND OPTIONAL (3 points)
# migrations.py
#
# This file is responsible for managing database migrations. Migrations allow you to manage changes
# to the database schema over time, including creating tables, adding columns, and modifying the schema.
#
# Students are required to implement the following methods to perform migration tasks on the database.
#
# Example migration tasks include:
#   - Creating a new table.
#   - Adding new columns to an existing table.
#   - Removing columns from an existing table.
#   - Renaming columns in a table.
#   - Altering column types or constraints.
#
# Each method should:
#   - Open a connection and cursor to the database.
#   - Ensure the connection and cursor are properly closed after the operation, even in case of errors.
#   - Handle exceptions with appropriate error messages.
#   - Commit the transaction if the operation is successful, and rollback if there is an error.

from .dbconnectors import MySQL

class Migrations:

    @classmethod
    def create_table(cls, table_name, schema):
        """Create a new table in the database."""
        conn = None
        cursor = None
        try:
            db = MySQL()
            conn, cursor = db.get_db_connection()
            
            query = f"CREATE TABLE IF NOT EXISTS {table_name} ({schema})"
            cursor.execute(query)
            
            conn.commit()
            return True
            
        except Exception as e:
            if conn:
                conn.rollback()
            print("Create table migration error: " + str(e))
            return False
        finally:
            if cursor:
                cursor.close()
            if conn:
                conn.close()

    @classmethod
    def add_column(cls, table_name, column_name, column_type):
        """Add a new column to an existing table."""
        conn = None
        cursor = None
        try:
            db = MySQL()
            conn, cursor = db.get_db_connection()
            
            query = f"ALTER TABLE {table_name} ADD COLUMN {column_name} {column_type}"
            cursor.execute(query)
            
            conn.commit()
            return True
            
        except Exception as e:
            if conn:
                conn.rollback()
            print("Add column migration error: " + str(e))
            return False
        finally:
            if cursor:
                cursor.close()
            if conn:
                conn.close()

    @classmethod
    def remove_column(cls, table_name, column_name):
        """Remove a column from an existing table."""
        conn = None
        cursor = None
        try:
            db = MySQL()
            conn, cursor = db.get_db_connection()
            
            query = f"ALTER TABLE {table_name} DROP COLUMN {column_name}"
            cursor.execute(query)
            
            conn.commit()
            return True
            
        except Exception as e:
            if conn:
                conn.rollback()
            print("Remove column migration error: " + str(e))
            return False
        finally:
            if cursor:
                cursor.close()
            if conn:
                conn.close()

    @classmethod
    def rename_column(cls, table_name, old_column_name, new_column_name):
        """Rename a column in an existing table."""
        conn = None
        cursor = None
        try:
            db = MySQL()
            conn, cursor = db.get_db_connection()
            
            # First get the column type
            cursor.execute("DESCRIBE " + table_name)
            columns = cursor.fetchall()
            column_type = None
            for col in columns:
                if col[0] == old_column_name:
                    column_type = col[1]
                    break
            
            if not column_type:
                raise Exception("Column " + old_column_name + " not found")
            
            # MySQL syntax for renaming columns requires type
            query = "ALTER TABLE " + table_name + " CHANGE " + old_column_name + " " + new_column_name + " " + str(column_type)
            cursor.execute(query)
            
            conn.commit()
            return True
            
        except Exception as e:
            if conn:
                conn.rollback()
            print("Rename column migration error: " + str(e))
            return False
        finally:
            if cursor:
                cursor.close()
            if conn:
                conn.close()

    @classmethod
    def change_column_type(cls, table_name, column_name, new_column_type):
        """Change the data type of an existing column."""
        conn = None
        cursor = None
        try:
            db = MySQL()
            conn, cursor = db.get_db_connection()
            
            query = f"ALTER TABLE {table_name} MODIFY COLUMN {column_name} {new_column_type}"
            cursor.execute(query)
            
            conn.commit()
            return True
            
        except Exception as e:
            if conn:
                conn.rollback()
            print("Change column type migration error: " + str(e))
            return False
        finally:
            if cursor:
                cursor.close()
            if conn:
                conn.close()

    @classmethod
    def add_constraint(cls, table_name, constraint_type, column_name, constraint_name):
        """Add a constraint to a column (e.g., UNIQUE, NOT NULL)."""
        conn = None
        cursor = None
        try:
            db = MySQL()
            conn, cursor = db.get_db_connection()
            
            if constraint_type.upper() == "UNIQUE":
                query = f"ALTER TABLE {table_name} ADD CONSTRAINT {constraint_name} UNIQUE ({column_name})"
            elif constraint_type.upper() == "NOT NULL":
                query = f"ALTER TABLE {table_name} MODIFY COLUMN {column_name} NOT NULL"
            else:
                query = f"ALTER TABLE {table_name} ADD CONSTRAINT {constraint_name} {constraint_type} ({column_name})"
                
            cursor.execute(query)
            
            conn.commit()
            return True
            
        except Exception as e:
            if conn:
                conn.rollback()
            print("Add constraint migration error: " + str(e))
            return False
        finally:
            if cursor:
                cursor.close()
            if conn:
                conn.close()

    @classmethod
    def remove_constraint(cls, table_name, constraint_name):
        """Remove a constraint from a column."""
        conn = None
        cursor = None
        try:
            db = MySQL()
            conn, cursor = db.get_db_connection()
            
            query = f"ALTER TABLE {table_name} DROP CONSTRAINT {constraint_name}"
            cursor.execute(query)
            
            conn.commit()
            return True
            
        except Exception as e:
            if conn:
                conn.rollback()
            print("Remove constraint migration error: " + str(e))
            return False
        finally:
            if cursor:
                cursor.close()
            if conn:
                conn.close()

    @classmethod
    def rename_table(cls, old_table_name, new_table_name):
        """Rename a table."""
        conn = None
        cursor = None
        try:
            db = MySQL()
            conn, cursor = db.get_db_connection()
            
            query = f"RENAME TABLE {old_table_name} TO {new_table_name}"
            cursor.execute(query)
            
            conn.commit()
            return True
            
        except Exception as e:
            if conn:
                conn.rollback()
            print("Rename table migration error: " + str(e))
            return False
        finally:
            if cursor:
                cursor.close()
            if conn:
                conn.close()

    @classmethod
    def apply_migration(cls, migration_file):
        """Apply a migration from a file."""
        conn = None
        cursor = None
        try:
            db = MySQL()
            conn, cursor = db.get_db_connection()
            
            # Read migration file and execute SQL
            with open(migration_file, 'r') as f:
                migration_sql = f.read()
                
            # Split by semicolon and execute each statement
            statements = [stmt.strip() for stmt in migration_sql.split(';') if stmt.strip()]
            for statement in statements:
                if statement:
                    cursor.execute(statement)
            
            conn.commit()
            return True
            
        except Exception as e:
            if conn:
                conn.rollback()
            print("Apply migration error: " + str(e))
            return False
        finally:
            if cursor:
                cursor.close()
            if conn:
                conn.close()

    @classmethod
    def rollback_migration(cls, migration_file):
        """Rollback a migration from a file."""
        conn = None
        cursor = None
        try:
            db = MySQL()
            conn, cursor = db.get_db_connection()
            
            # Read rollback SQL from file
            with open(migration_file, 'r') as f:
                rollback_sql = f.read()
                
            # Split by semicolon and execute each statement
            statements = [stmt.strip() for stmt in rollback_sql.split(';') if stmt.strip()]
            for statement in statements:
                if statement:
                    cursor.execute(statement)
            
            conn.commit()
            return True
            
        except Exception as e:
            if conn:
                conn.rollback()
            print("Rollback migration error: " + str(e))
            return False
        finally:
            if cursor:
                cursor.close()
            if conn:
                conn.close()



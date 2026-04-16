"""
Aiven PostgreSQL Setup for Event Ticket Sales

This script connects to your Aiven PostgreSQL database and sets up the event ticket sales
database with the required tables and test data.

Required packages:
pip install psycopg2-binary python-dotenv

You need to have a .env file with your Aiven database credentials.
"""

import os
import psycopg2
from psycopg2 import sql
from psycopg2.extensions import ISOLATION_LEVEL_AUTOCOMMIT
from dotenv import load_dotenv

def setup_event_tickets_database():
    """Connect to Aiven PostgreSQL and set up the event ticket sales database"""
    
    # Load environment variables from .env file
    load_dotenv()
    
    # Get database credentials from environment variables
    db_config = {
        'host': os.getenv('DB_HOST'),
        'port': os.getenv('DB_PORT', '5432'),
        'database': os.getenv('DB_NAME', 'defaultdb'),
        'user': os.getenv('DB_USER'),
        'password': os.getenv('DB_PASSWORD')
    }
    
    # Check if all required credentials are provided
    missing_credentials = [key for key, value in db_config.items() if not value]
    if missing_credentials:
        print("Missing database credentials. Please set the following environment variables:")
        for cred in missing_credentials:
            print(f"  - {cred.upper()}")
        return
    
    try:
        print("=== Connecting to Aiven PostgreSQL ===")
        print(f"Host: {db_config['host']}")
        print(f"Port: {db_config['port']}")
        print(f"Database: {db_config['database']}")
        print(f"User: {db_config['user']}")
        
        # Connect to Aiven PostgreSQL
        conn = psycopg2.connect(**db_config)
        conn.set_isolation_level(ISOLATION_LEVEL_AUTOCOMMIT)
        cursor = conn.cursor()
        
        print("Connected successfully!")
        
        # Read and execute setup script
        print("\n=== Setting up Event Ticket Sales Database ===")
        with open('postgresql_event_tickets_setup.sql', 'r', encoding='utf-8') as f:
            setup_sql = f.read()
        
        # Execute setup script
        cursor.execute(setup_sql)
        print("Database tables created and populated with test data")
        
        # Verify data was inserted
        print("\n=== Verifying data insertion ===")
        
        # Check users
        cursor.execute("SELECT COUNT(*) FROM users")
        users_count = cursor.fetchone()[0]
        print(f"Users: {users_count}")
        
        # Check events
        cursor.execute("SELECT COUNT(*) FROM events")
        events_count = cursor.fetchone()[0]
        print(f"Events: {events_count}")
        
        # Check tickets
        cursor.execute("SELECT COUNT(*) FROM tickets")
        tickets_count = cursor.fetchone()[0]
        print(f"Tickets: {tickets_count}")
        
        # Show sample data
        print("\n=== Sample Data ===")
        cursor.execute("SELECT name, price FROM events ORDER BY price DESC LIMIT 5")
        events = cursor.fetchall()
        print("Top 5 Events by Price:")
        for event in events:
            print(f"  {event[0]}: {event[1]} UAH")
        
        conn.close()
        print("\n=== Event Ticket Sales Database Setup Completed! ===")
        
    except psycopg2.OperationalError as e:
        print(f"Connection error: {e}")
        print("\nPlease check:")
        print("1. Your Aiven database is running")
        print("2. Connection details in .env file are correct")
        print("3. Your IP is whitelisted in Aiven (if required)")
    except Exception as e:
        print(f"Error: {e}")

if __name__ == "__main__":
    setup_event_tickets_database()

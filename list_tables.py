import mysql.connector

def list_tables():
    try:
        conn = mysql.connector.connect(
            host='localhost',
            port=3307,
            user='root',
            password='admin123',
            database='civicworks'
        )
        cursor = conn.cursor()
        cursor.execute("SHOW TABLES")
        for table in cursor:
            print(table)
        cursor.close()
        conn.close()
    except Exception as e:
        print(f"Error: {e}")

if __name__ == "__main__":
    list_tables()

import mysql.connector

def list_dbs():
    try:
        conn = mysql.connector.connect(
            host='localhost',
            port=3307,
            user='root',
            password='admin123'
        )
        cursor = conn.cursor()
        cursor.execute("SHOW DATABASES")
        for db in cursor:
            print(db)
        cursor.close()
        conn.close()
    except Exception as e:
        print(f"Error: {e}")

if __name__ == "__main__":
    list_dbs()

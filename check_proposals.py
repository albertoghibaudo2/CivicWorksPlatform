import mysql.connector
import sys

def check_db():
    try:
        conn = mysql.connector.connect(
            host='localhost',
            port=3307,
            user='root',
            password='rootpassword',
            database='civic_works_db'
        )
        cursor = conn.cursor(dictionary=True)
        
        print("--- Budget Proposals ---")
        cursor.execute("SELECT id, project_id, company_name, amount, description FROM budget_proposals ORDER BY id DESC LIMIT 5")
        rows = cursor.fetchall()
        for row in rows:
            print(row)
            
        print("\n--- Projects ---")
        cursor.execute("SELECT id, title, status FROM projects ORDER BY id DESC LIMIT 5")
        rows = cursor.fetchall()
        for row in rows:
            print(row)
            
        cursor.close()
        conn.close()
    except Exception as e:
        print(f"Error: {e}")

if __name__ == "__main__":
    check_db()

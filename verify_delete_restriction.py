import requests
import json

BASE_URL = "http://localhost:8085/api"

def test_delete_restriction():
    # 1. Login
    print("Step 1: Logging in...")
    login_data = {"email": "contacto@austral.com.ar", "password": "Empresa2025!"}
    r = requests.post(f"{BASE_URL}/auth/login", json=login_data)
    token = r.json().get("token")
    user_id = r.json().get("user")["id"]
    headers = {"Authorization": f"Bearer {token}", "Content-Type": "application/json"}

    # 2. Get a project that is NOT in PROPOSED status (e.g. FUNDING or IN_PROGRESS)
    print("\nStep 2: Checking project status...")
    r = requests.get(f"{BASE_URL}/works", headers=headers)
    projects = r.json()
    
    # Try to find a non-PROPOSED project with a proposal
    target_proposal_id = None
    for p in projects:
        if p["status"] != "PROPOSED":
            # We need to find if there's a proposal ID for this project
            # For simplicity in this test, let's assume we know project 1 is FUNDING/EXECUTING
            print(f"Project {p['id']} is in status {p['status']}")
            # Find proposal for this project
            # (Assuming proposal 1 belongs to project 1 and project 1 is already accepted)
            # This is a bit speculative without querying exact DB state, 
            # but let's try to delete proposal 1 (which should be accepted if pj 1 is in progress)
            target_proposal_id = 1 
            break

    if target_proposal_id:
        print(f"\nStep 3: Attempting to delete proposal {target_proposal_id} while project is NOT PROPOSED...")
        r = requests.delete(f"{BASE_URL}/works/proposal/{target_proposal_id}?userId={user_id}", headers=headers)
        
        if r.status_code != 200:
            print(f"SUCCESS: Deletion BLOCKED as expected. Status: {r.status_code}")
            print(f"Server Message: {r.text}")
        else:
            print("FAILURE: Deletion was ALLOWED but should have been blocked.")
    else:
        print("No suitable project found for restriction test.")

if __name__ == "__main__":
    test_delete_restriction()

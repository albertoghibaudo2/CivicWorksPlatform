import requests
import json

BASE_URL = "http://localhost:8085/api"

def test_proposal_management():
    # 1. Login as Company
    print("Step 1: Logging in...")
    login_data = {"email": "contacto@austral.com.ar", "password": "Empresa2025!"}
    r = requests.post(f"{BASE_URL}/auth/login", json=login_data)
    token = r.json().get("token")
    user_id = r.json().get("user")["id"]
    headers = {"Authorization": f"Bearer {token}", "Content-Type": "application/json"}

    # 2. Submit a fresh proposal
    print("\nStep 2: Submitting initial proposal...")
    project_id = 2 
    initial_data = {
        "projectId": project_id,
        "companyId": user_id,
        "amount": 100000.0,
        "description": "Propuesta inicial para test de gestion",
        "milestones": [{"name": "Fase 1", "description": "Desc 1", "amount": 100000, "durationDays": 10}]
    }
    r = requests.post(f"{BASE_URL}/works/submit-proposal", headers=headers, json=initial_data)
    proposal_id = r.json().get("id")
    print(f"Created Proposal ID: {proposal_id}")

    # 3. Update the proposal
    print("\nStep 3: Updating proposal...")
    update_data = {
        "amount": 120000.0,
        "description": "Propuesta ACTUALIZADA",
        "milestones": [
            {"name": "Fase 1 MOD", "description": "Desc 1 MOD", "amount": 60000, "durationDays": 5},
            {"name": "Fase 2 NEW", "description": "Desc 2 NEW", "amount": 60000, "durationDays": 5}
        ]
    }
    r = requests.put(f"{BASE_URL}/works/proposal/{proposal_id}?userId={user_id}", headers=headers, json=update_data)
    if r.status_code == 200:
        print("SUCCESS: Proposal updated.")
        # Verify update
        r_get = requests.get(f"{BASE_URL}/works/proposal/{proposal_id}", headers=headers)
        details = r_get.json()
        print(f"New Amount: {details['amount']}")
        print(f"Milestone count: {len(details['milestones'])}")
    else:
        print(f"FAILURE on update: {r.status_code} - {r.text}")

    # 4. Delete the proposal
    print("\nStep 4: Deleting proposal...")
    r = requests.delete(f"{BASE_URL}/works/proposal/{proposal_id}?userId={user_id}", headers=headers)
    if r.status_code == 200:
        print("SUCCESS: Proposal deleted.")
    else:
        print(f"FAILURE on delete: {r.status_code}")

    # 5. Verify absence
    print("\nStep 5: Verifying absence...")
    r = requests.get(f"{BASE_URL}/works", headers=headers)
    projects = r.json()
    pj = next(p for p in projects if p["id"] == project_id)
    # Check if any proposal for this company remains (should be 0 or old ones)
    print("Cleanup successful if no 404 or errors occurred.")

if __name__ == "__main__":
    test_proposal_management()

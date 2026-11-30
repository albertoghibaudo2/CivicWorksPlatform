import requests
import json

BASE_URL = "http://localhost:8085/api"

def test_multi_phase_proposal():
    # 1. Login as Company
    print("Step 1: Logging in as company...")
    login_data = {"email": "contacto@austral.com.ar", "password": "Empresa2025!"}
    r = requests.post(f"{BASE_URL}/auth/login", json=login_data)
    token = r.json().get("token")
    user_id = r.json().get("user")["id"]
    headers = {"Authorization": f"Bearer {token}", "Content-Type": "application/json"}
    print(f"Logged in. Token: {token[:10]}...")

    # 2. Get a proposed project
    print("\nStep 2: Finding a proposed project...")
    r = requests.get(f"{BASE_URL}/works", headers=headers)
    projects = r.json()
    project = next((p for p in projects if p["status"] == "PROPOSED"), None)
    if not project:
        print("No proposed projects found. Using ID 5 as fallback.")
        project_id = 5
    else:
        project_id = project["id"]
        print(f"Found project ID: {project_id}")

    # 3. Submit Multi-Phase Proposal
    print("\nStep 3: Submitting multi-phase proposal...")
    proposal_data = {
        "projectId": project_id,
        "companyId": user_id,
        "amount": 150000.0,
        "description": "Propuesta integral con 3 fases",
        "milestones": [
            {"name": "Fase 1: Inicio", "description": "Preparación del terreno", "amount": 30000.0, "durationDays": 10, "attachmentUrl": "/api/uploads/plan1.pdf"},
            {"name": "Fase 2: Estructura", "description": "Levantamiento de vigas", "amount": 70000.0, "durationDays": 30, "attachmentUrl": "/api/uploads/plan2.pdf"},
            {"name": "Fase 3: Terminaciones", "description": "Pintura y detalles", "amount": 50000.0, "durationDays": 15}
        ]
    }
    
    r = requests.post(f"{BASE_URL}/works/submit-proposal", headers=headers, json=proposal_data)
    if r.status_code == 200:
        print("SUCCESS: Proposal submitted.")
        proposal_id = r.json().get("id")
        print(f"Proposal ID: {proposal_id}")
        
        # 4. Verify in Post history
        print("\nStep 4: Verifying in project posts...")
        r = requests.get(f"{BASE_URL}/works/{project_id}/posts?channel=PUBLIC", headers=headers)
        posts = r.json()
        bid_post = next((p for p in posts if p.get("budgetProposalId") == proposal_id), None)
        if bid_post:
            print("SUCCESS: Bid found in project chat.")
            # Check for milestones indirectly through details (would usually query proposal details)
        else:
            print("FAILURE: Bid not found in chat history.")
            
        # 5. Check Proposal Details directly
        print("\nStep 5: Checking proposal details directly...")
        r = requests.get(f"{BASE_URL}/works/proposal/{proposal_id}", headers=headers)
        details = r.json()
        saved_milestones = details.get("milestones", [])
        print(f"Retrieved {len(saved_milestones)} milestones.")
        if len(saved_milestones) == 3:
            print("SUCCESS: All 3 phases persisted correctly.")
            for m in saved_milestones:
                print(f" - {m['name']}: ${m['amount']} ({m['durationDays']} days)")
        else:
            print("FAILURE: Milestone count mismatch.")
            
    else:
        print(f"FAILURE: Status {r.status_code}")
        print(r.text)

if __name__ == "__main__":
    test_multi_phase_proposal()

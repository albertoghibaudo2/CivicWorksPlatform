import requests
import json

BASE_URL = "http://localhost:8081/api/work"

def test_proposal_visibility():
    # Attempt to submit a proposal for an existing project (ID 1 assumed from previous context)
    proposal = {
        "projectId": 1,
        "companyId": 3, # Assuming user 3 is a company
        "amount": 55000.0,
        "description": "Propuesta de prueba para visibilidad",
        "milestones": [
            {
                "name": "Fase 1",
                "description": "Inicio",
                "amount": 20000.0,
                "durationDays": 10
            }
        ]
    }
    
    # We might need to bypass gateway for direct backend test if port 8081 is accessible
    try:
        response = requests.post(f"{BASE_URL}/submit-proposal", json=proposal)
        print(f"Submit Status: {response.status_code}")
        if response.status_code == 200:
            print("Proposal submitted successfully.")
            
            # Now check if a SocialPost was created
            # We fetch posts for project 1, channel GLOBAL
            chat_url = "http://localhost:8081/api/chat/1/GLOBAL"
            chat_res = requests.get(chat_url)
            print(f"Chat Fetch Status: {chat_res.status_code}")
            if chat_res.status_code == 200:
                posts = chat_res.json()
                found = any(p.get('budgetProposalId') is not None and p.get('content') == proposal['description'] for p in posts)
                if found:
                    print("SUCCESS: SocialPost found for the proposal!")
                else:
                    print("FAILURE: SocialPost not found in chat.")
    except Exception as e:
        print(f"Error during test: {e}")

if __name__ == "__main__":
    test_proposal_visibility()

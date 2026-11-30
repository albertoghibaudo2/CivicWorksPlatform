import requests
import json
import time
import os

BASE_URL = "http://localhost:8085/api"

def log_test(name, success, message=""):
    status = "✅ PASS" if success else "❌ FAIL"
    print(f"[{status}] {name}: {message}")

def run_suite():
    print("--- 🚀 INICIANDO QA SUITE: PROPUESTAS Y ARCHIVOS ---")
    
    # 1. Login Empresa
    company_email = "contacto@austral.com.ar"
    r_login = requests.post(f"{BASE_URL}/auth/login", json={"email": company_email, "password": "Empresa2025!"})
    if r_login.status_code != 200:
        log_test("Login Empresa", False, f"Status: {r_login.status_code}")
        return
    
    token = r_login.json()["token"]
    company_id = r_login.json()["user"]["id"]
    headers = {"Authorization": f"Bearer {token}"}
    log_test("Login Empresa", True)

    # 2. Subida de Archivo
    try:
        # Create a dummy file
        with open("test_file.txt", "w") as f:
            f.write("Este es un archivo de prueba para QA")
        
        with open("test_file.txt", "rb") as f:
            files = {"file": f}
            r_upload = requests.post(f"{BASE_URL}/uploads", files=files, headers=headers)
        
        if r_upload.status_code == 200:
            file_url = r_upload.text
            log_test("Subida de Archivo", True, f"URL: {file_url}")
        else:
            log_test("Subida de Archivo", False, f"Status: {r_upload.status_code}")
            return
        os.remove("test_file.txt")
    except Exception as e:
        log_test("Subida de Archivo", False, f"Error: {e}")
        return

    # 3. Envío de Propuesta (Empresa)
    # Get a project ID first (assume there's at least one in PROPOSED)
    r_works = requests.get(f"{BASE_URL}/works", headers=headers)
    try:
        projects = r_works.json()
    except:
        print(f"Error: No se pudo parsear JSON de /works. Status: {r_works.status_code}")
        return
    
    project_id = None
    for p in projects:
        if p["status"] == "PROPOSED":
            project_id = p["id"]
            break
    
    if not project_id:
        log_test("Envío de Propuesta", False, "No se encontró ningún proyecto en fase PROPOSED")
        return

    proposal_data = {
        "projectId": project_id,
        "companyId": company_id,
        "amount": 25000.50,
        "description": "Propuesta integral de mejoras viales con adjunto",
        "attachmentUrl": file_url
    }
    
    r_prop = requests.post(f"{BASE_URL}/works/submit-proposal", json=proposal_data, headers=headers)
    if r_prop.status_code == 200:
        prop_id = r_prop.json()["id"]
        log_test("Envío de Propuesta", True, f"Prop ID: {prop_id}")
        
        # 4. Verificación de Adjunto en Propuesta
        r_get_prop = requests.get(f"{BASE_URL}/works/proposal/{prop_id}", headers=headers)
        saved_url = r_get_prop.json().get("attachmentUrl")
        log_test("Verificación de Adjunto", saved_url == file_url, f"URL Guardada: {saved_url}")
    else:
        log_test("Envío de Propuesta", False, f"Status: {r_prop.status_code} - {r_prop.text}")

    print("--- 🏁 FIN DE QA SUITE ---")

if __name__ == "__main__":
    run_suite()

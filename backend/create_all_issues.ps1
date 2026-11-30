# Create Subtask for Frontend Engineer - US-013 Rating System and Final Validation Dialog
$ratingIssue = @{
    title = "US-013 Implementar Sistema de Calificación de Empresas (Rating System & Dialogo Final)"
    description = "" + [Environment]::NewLine * 2 +
    "## Criterios de Aceptación:" + [Environment]::NewLine +
    "- Estrellas 1-5 + reseña textual obligatoria" + [Environment]·NewLine +
    "- SOLO ciudadanos pueden calificar (NO empresas)" + [Environment]·NewLine +  
    "- Un ciudadano = un voto por proyecto máximo" + [Environment]·NewLine + 
    "- Afecta Reputation Score publico de empresa en licitaciones futuras" + [Environment]·NewLine * 2 +
    
    "## Frontend Requerido (Flutter):" + [Environment]·NewLine +
    "1. Create rating_dialog.dart widget:" + [Environment]·NewLine +
    "- Dialog automatico al finalizar ultimo hito (US-013 requirement)" + [Environment]·NewLine +
    "- 5 estrellas interactivas con pub: flutter_rating_bar" + [Environment]·NewLine + 
    "- Textfield para reseña obligatoria (max 500 chars)" + [Environment]·NewLine +
    "- Submit a POST request to: /api/works/{id}/rate" + [Environment]·NewLine * 2 +
    
    "2. Create project_summary_screen.dart:" + [Environment]·NewLine +
    "- Mostrar status de todos hitos (deben estar COMPLETED)" + [Environment]·NewLine +
    "- Botón 'Calificar Proyecto Final' solo si todos hitos validados" + [Environment]·NewLine + 
    "- Mostrar historial de calificaciones previas con fl_chart (si hay ratings)" + [Environment]·NewLine +
    "- Endpoint GET /api/companies/{id}/ratings para historial" + [Environment]·NewLine * 2 +

    "## API Mismo en docs/API_CONTRACT.md:" + [Environment]·NewLine +
    "- Añadir documentación POST /api/works/{projectId}/rate con RequestBody:" + [Environment]·NewLine +
    "{ \"starRating\": 5, \"reviewText\": \"Excelente trabajo\", \"projectId\": 123 }" + [Environment]·NewLine * 2 +

    "## QA Testing Puntos:" + [Environment]·NewLine +
    "1. Empresa NO puede ser asignada como autor en rating submission (backend validation)" + [Environment]·NewLine +
    "2. Verificar que userId en request sea el authenticated principal, NO client-supplied" + [Environment]·NewLine +
    "3. Validar que maximo 1 rating por ciudadano/proyecto" + [Environment]·NewLine +
    "4. Manejar caso donde empresa tiene 0 ratings (score por defecto: N/A o promedio vacio)"
} | ConvertTo-Json -Depth 25

$body = @{
    title = $ratingIssue.title
    description = $ratingIssue.description
    parentId = "$env:PAPERCLIP_TASK_ID"
    assigneeAgentId = "26496f4a-571a-488a-a0f5-898177f72232"
    priority = "high"
} | ConvertTo-Json -Depth 25

$response = Invoke-WebRequest -Uri "$env:PAPERCLIP_API_URL/api/companies/$env:PAPERCLIP_COMPANY_ID/issues" `
    -Method POST `
    -Headers @{
        Authorization = "Bearer $env:PAPERCLIP_API_KEY"
        Content-Type = "application/json"
    } `
    -Body $body

Write-Host "Subtask Created Successfully!" -ForegroundColor Green
$response.Content | ConvertFrom-Json | Format-List

# Store issue id for reference
$issueId = (ConvertFrom-Json $response.Content).id
Set-Content -Path (Split-Path -Parent $MyInvocation.MyCommand.Path)\last_created_issue.txt `
    -Value $issueId

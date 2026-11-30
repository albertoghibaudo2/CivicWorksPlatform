# US-014: Gestión Administrativa de Datos de Censo

**Estado**: Funcional (Admin tool) ✅

## 📝 Descripción
Como administrador de la plataforma, quiero poder cargar y actualizar los archivos de demografía oficial para que los quórums de votación sean precisos según los cambios poblacionales.

## ⚙ Criterios de Aceptación
- [ ] Importación masiva de datos desde archivos Excel/CSV del Censo Nacional (INDEC).
- [ ] Actualización dinámica de los denominadores de población por localidad.
- [ ] Auditoría de cambios para saber quién y cuándo actualizó los datos demográficos.

## 🛠 Desarrollo (Historia Técnica)
- **Backend**: `LocalityDemographicsController` con soporte para multipart-file upload.
- **Frontend**: Panel de administración web (CivicWorks Admin).

## 🧪 Pruebas de QA
1. **Validación de Formato**: Intentar subir un CSV con columnas desordenadas y verificar que el sistema lance un error descriptivo.
2. **Escalabilidad**: Cargar el set completo de localidades de Argentina (aprox. 3000) y verificar la velocidad de consulta en los buscadores.

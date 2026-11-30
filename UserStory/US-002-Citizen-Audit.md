# US-002: Auditoría Ciudadana Multimedia y Chat Abierto

**Estado**: Completado ✅

## 📝 Descripción
Como ciudadano, quiero poder subir mis propias fotos y videos al chat de la obra para actuar como auditor social y contrastar la evidencia proporcionada por la empresa.

## ⚙ Criterios de Aceptación
- [x] El chat debe permanecer habilitado durante las fases de ejecución y validación.
- [x] Los ciudadanos deben poder adjuntar archivos multimedia (imágenes, video, documentos) a sus mensajes.
- [x] Las evidencias ciudadanas deben ser visibles para todos los participantes del proyecto.
- [x] Posibilidad de asociar un mensaje o denuncia a un hito específico del proyecto.

## 🛠 Desarrollo (Historia Técnica)
- **Frontend**: 
  - Remoción de la restricción de estado en `_ChatTab` de `ProjectDiscussionScreen.dart`.
  - Habilitación del `_buildMilestoneSelector` para todos los roles de usuario.
- **Backend**: 
  - Verificación de persistencia en `SocialPost` para tipos de media enriquecidos.

## 🧪 Pruebas de QA
1. **Prueba de Media**: Subir una foto desde un usuario Ciudadano en un proyecto con status `IN_PROGRESS`.
2. **Prueba de Visibilidad**: Verificar que un usuario Empresa vea la foto subida por el ciudadano en tiempo real.
3. **Prueba de Asociación**: Enviar un mensaje ciudadano seleccionando el "Hito 2" y verificar que el post lo mencione.

# US-003: Solicitudes de Cambio y Gobernanza Democrática

**Estado**: Completado ✅

## 📝 Descripción
Como empresa contratista, quiero poder solicitar ajustes en el presupuesto o en los plazos de entrega cuando surjan imprevistos, sabiendo que estos cambios deben ser validados democráticamente por la comunidad.

## ⚙ Criterios de Aceptación
- [x] Interfaz para que las empresas creen solicitudes de cambio (Change Requests).
- [x] Formato comparativo: valor original vs. valor propuesto.
- [x] Sistema de votación para ciudadanos (Aprobar/Rechazar).
- [x] Aplicación automática de los cambios aprobados al Smart Contract del proyecto.

## 🛠 Desarrollo (Historia Técnica)
- **Backend**: 
  - Entidad `ProjectChangeRequest` con lógica de quórum de validación.
  - Endpoints `/api/works/change-request` y `/api/works/change-request/{id}/vote`.
- **Frontend**: 
  - Diálogo `_ChangeRequestDialog` para la creación de solicitudes por parte de la empresa ejecutora.
  - Widget `_ChangeRequestVoteWidget` integrado en las burbujas de chat.

## 🧪 Pruebas de QA
1. **Prueba de Gobernanza**: Verificar que un cambio propuesto en el presupuesto NO actualice el proyecto hasta que el ciudadano vote.
2. **Prueba de Quórum**: Simular votos hasta alcanzar el 10% de la población y verificar que los valores del proyecto se actualicen automáticamente.
3. **Prueba de Rechazo**: Verificar que si los votos negativos superan el umbral o no se alcanza el apoyo, el proyecto mantenga sus valores originales.

# US-006: Creación de Propuesta de Obra (Ciudadano)

**Estado**: Funcional (Refactorizado) ✅

## 📝 Descripción
Como ciudadano, quiero identificar una falla o necesidad en mi entorno (ej. un bache, falta de luz) y proponer una obra para que empresas y otros vecinos se sumen.

## ⚙ Criterios de Aceptación
- [ ] El ciudadano selecciona la ubicación en un mapa 3D interactivo.
- [ ] Define un Título, Descripción y categoría de la obra.
- [ ] **Importante**: El ciudadano NO debe estimar presupuestos, ya que esto lo hacen los especialistas (empresas).
- [ ] La propuesta queda en estado `PROPOSED` y se visualiza con un marcador amarillo en el mapa.

## 🛠 Desarrollo (Historia Técnica)
- **Frontend**: Refactorización de `ProposalDialog` para eliminar campos monetarios.
- **Backend**: `PublicWorkController.proposeProject` asocia la propuesta al `authorId` del ciudadano.

## 🧪 Pruebas de QA
1. **Geolocalización**: Verificar que las coordenadas (Lat/Lng) se capturen correctamente desde el marcador del mapa.
2. **Flujo de Visibilidad**: Asegurar que una propuesta recién creada aparezca inmediatamente en el mapa de todos los usuarios de la zona.

# US-007: Presupuesto y Plan de Hitos (Empresa)

**Estado**: Funcional ✅

## 📝 Descripción
Como empresa contratista, quiero proponer un presupuesto detallado y un cronograma de hitos para una obra propuesta por un ciudadano, compitiendo por ganar el proyecto.

## ⚙ Criterios de Aceptación
- [ ] La empresa puede ver todas las propuestas ciudadanas abiertas.
- [ ] Debe ingresar un Monto Total y desglosarlo en al menos 1 hito.
- [ ] Cada hito requiere: Nombre, Descripción, Monto ($) y Plazo Estimado (días).
- [ ] La propuesta se asocia al proyecto y queda a la espera de votos ciudadanos.

## 🛠 Desarrollo (Historia Técnica)
- **Backend**: Entidad `BudgetProposal` y `ProposalMilestone`.
- **Frontend**: `_showProposalDialog` en `ProjectDiscussionScreen.dart` permite a las empresas armar la estructura de hitos dinámicamente.

## 🧪 Pruebas de QA
1. **Validación de Dinero**: El total de los hitos debe coincidir con el presupuesto total del proyecto.
2. **Edición**: Una empresa puede modificar su presupuesto mientras el proyecto siga en fase `PROPOSED`.

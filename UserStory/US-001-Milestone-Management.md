# US-001: Gestión de Hitos Iterativos y Financiamiento Adaptativo

**Estado**: Completado ✅

## 📝 Descripción
Como gestor del sistema, quiero que las obras se dividan en fases verificables (hitos) para asegurar que el dinero se libere solo contra avance real y validado por la comunidad.

## ⚙ Criterios de Aceptación (Condiciones de Validación)
- [x] Las empresas deben poder enviar propuestas de presupuesto con múltiples hitos.
- [x] El sistema debe rastrear el "Hito Actual" (`currentMilestoneIndex`).
- [x] El monto a recaudar por los patrocinadores debe ser igual al monto del hito activo (no al total de la obra).
- [x] El pago a la empresa debe realizarse automáticamente al validarse el hito por la comunidad.

## 🛠 Desarrollo (Historia Técnica)
- **Backend**: 
  - Entidad `ProposalMilestone` con estados `PENDING`, `IN_PROGRESS`, `VALIDATING`, `VALIDATED`.
  - Método `executeMilestonePayment` en `PublicWorkService`.
- **Frontend**: 
  - Widget de progreso en el chat que visualiza el estado de cada fase.
  - Sincronización de modelos de datos `Project` y `Milestone`.

## 🧪 Pruebas de QA
1. **Prueba de Pago**: Al alcanzar el 10% de votos positivos en un hito, verificar que el saldo de la empresa aumente por el `amount` del hito.
2. **Prueba de Secuencia**: Al terminar el Hito 0, el sistema debe habilitar automáticamente el Hito 1.
3. **Prueba de Recaudación**: Verificar que el objetivo de donación cambie al valor del siguiente hito.

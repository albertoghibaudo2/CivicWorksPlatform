# US-009: Financiamiento Participativo (Sponsorship)

**Estado**: Funcional ✅

## 📝 Descripción
Como ciudadano o empresa interesada, quiero aportar fondos a un proyecto que me beneficia (ej. iluminación en mi cuadra) para acelerar su ejecución y asegurar que se alcancen los objetivos financieros de cada hito.

## ⚙ Criterios de Aceptación
- [ ] El usuario puede elegir un monto para aportar al hito actual del proyecto.
- [ ] El pago se debita de la `walletBalance` del usuario y se mantiene en "Escrow" hasta la validación.
- [ ] Visualización en tiempo real del progreso de recaudación (Barra de porcentaje).

## 🛠 Desarrollo (Historia Técnica)
- **Backend**: Lógica de `Transaction` y actualización de `currentCollected` en `PublicWorkProject`.
- **Frontend**: Botón "Patrocinar" con selector de monto.

## 🧪 Pruebas de QA
1. **Prueba de Saldo**: Verificar que tras patrocinar \$1000, el saldo del usuario disminuya exactamente esa cantidad.
2. **Prueba de Meta**: Verificar que al llegar al 100% de recaudación del hito, el proyecto habilite la fase de ejecución.

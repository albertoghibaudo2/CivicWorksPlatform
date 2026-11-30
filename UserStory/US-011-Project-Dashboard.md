# US-011: Dashboard de Transparencia e Impacto Social

**Estado**: Planificado / Prototipeado 🕒

## 📝 Descripción
Como ciudadano o funcionario público, quiero ver estadísticas agregadas sobre el uso de los fondos, la eficiencia de las empresas y el nivel de satisfacción comunitaria para asegurar la rendición de cuentas.

## ⚙ Criterios de Aceptación
- [ ] Gráficos de inversión total por localidad.
- [ ] Ranking de cumplimiento de empresas (días de retraso promedio).
- [ ] Indicador de "Confianza Ciudadana" basado en votos de validación.
- [ ] Exportación de datos en formato abierto (CSV/JSON).

## 🛠 Desarrollo (Historia Técnica)
- **Backend**: Implementación de consultas de agregación en `PublicWorkRepository` y `TransactionRepository`.
- **Frontend**: Nueva pantalla `StatisticsScreen` con la librería `fl_chart`.

## 🧪 Pruebas de QA
1. **Precisión de Datos**: El total invertido en el dashboard debe coincidir con la suma de todas las `Transaction` confirmadas en la BD.
2. **Actualización**: Verificar que tras la validación de un hito, las estadísticas se actualicen en tiempo real.

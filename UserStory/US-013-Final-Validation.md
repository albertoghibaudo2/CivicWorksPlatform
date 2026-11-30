# US-013: Finalización de Obra y Calificación de Empresa

**Estado**: Funcional ✅

## 📝 Descripción
Como ciudadano, una vez que la obra está marcada como terminada al 100%, quiero otorgar una calificación final a la empresa y dejar un comentario de cierre para que otros vecinos conozcan la calidad de su trabajo.

## ⚙ Criterios de Aceptación
- [ ] Solo habilitado cuando todos los hitos están en estado `COMPLETED`.
- [ ] Sistema de estrellas (1-5) y reseña textual obligatoria.
- [ ] La calificación afecta el "Reputational Score" público de la empresa en sus futuras licitaciones.

## 🛠 Desarrollo (Historia Técnica)
- **Backend**: Nueva tabla `CompanyRating` y trigger para actualizar el promedio en la tabla `User` (Role COMPANY).
- **Frontend**: Diálogo de calificación automática al detectar el fin del último hito.

## 🧪 Pruebas de QA
1. **Privilegios**: Verificar que la empresa NO pueda calificarse a sí misma.
2. **Integridad**: Asegurar que un ciudadano solo pueda calificar una vez por proyecto.

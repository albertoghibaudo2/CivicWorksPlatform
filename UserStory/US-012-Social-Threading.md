# US-012: Hilos de Conversación y Respuestas (Threading)

**Estado**: Funcional ✅

## 📝 Descripción
Como usuario del chat vecinal, quiero poder responder directamente a un mensaje de otro vecino para mantener el debate organizado por temas y no perder el contexto en chats muy activos.

## ⚙ Criterios de Aceptación
- [ ] Posibilidad de hacer "Swipe" o clic en "Responder" sobre un mensaje existente.
- [ ] Los mensajes respuesta deben mostrar una referencia visual (parent post) al original.
- [ ] Notificación al autor original cuando alguien responde a su hilo.

## 🛠 Desarrollo (Historia Técnica)
- **Backend**: Campo `parentPostId` en el modelo `SocialPost` de Redis.
- **Frontend**: Lógica de indentación y visualización de "Replies" en `ProjectDiscussionScreen`.

## 🧪 Pruebas de QA
1. **Jerarquía**: Verificar que al borrar un mensaje padre, las respuestas queden marcadas o se manejen correctamente (ej. "Mensaje eliminado").
2. **Contexto**: Al presionar la referencia al mensaje original, la pantalla debe hacer scroll automático hasta dicho mensaje.

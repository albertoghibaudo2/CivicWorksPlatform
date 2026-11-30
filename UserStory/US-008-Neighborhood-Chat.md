# US-008: Debate Vecinal y Foro de Proyecto

**Estado**: Funcional ✅

## 📝 Descripción
Como vecino, quiero poder compartir mis opiniones, fotos de la zona y dudas sobre un proyecto en un chat dedicado para que la decisión de financiamiento sea informada y comunitaria.

## ⚙ Criterios de Aceptación
- [ ] Todo proyecto tiene un canal de chat único.
- [ ] Los usuarios pueden enviar mensajes de texto y adjuntos multimedia.
- [ ] El chat permite asociar hilos de conversación a hitos específicos.
- [ ] Historial de mensajes persistente y visible para todos los roles.

## 🛠 Desarrollo (Historia Técnica)
- **Backend**: Microservicio de Chat basado en Redis (SocialPost).
- **Frontend**: `ProjectDiscussionScreen` con pestañas para "Chat" y "Detalles".

## 🧪 Pruebas de QA
1. **Prueba de Real-time**: Enviar un mensaje desde un dispositivo y verificar que llegue instantáneamente a otro.
2. **Prueba de Filtro**: Buscar mensajes específicos dentro del chat del proyecto.

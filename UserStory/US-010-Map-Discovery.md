# US-010: Descubrimiento Interactivo y Mapa 3D

**Estado**: Funcional ✅

## 📝 Descripción
Como ciudadano, quiero navegar por un mapa interactivo de mi ciudad para descubrir qué proyectos se están proponiendo, cuáles están en ejecución y cuáles necesitan financiamiento cerca de mi ubicación.

## ⚙ Criterios de Aceptación
- [ ] Visualización de marcadores de colores según el estado:
  - 🟡 **Amarillo**: Propuesta ciudadana (Sin presupuesto).
  - 🔵 **Azul**: Proyecto en fase de financiamiento.
  - 🟠 **Naranja**: Obra en ejecución.
  - 🟢 **Verde**: Obra finalizada.
- [ ] Pop-ups al presionar un marcador con resumen y acceso directo al chat/detalles.
- [ ] Geolocalización automática para centrar el mapa en la posición del usuario.

## 🛠 Desarrollo (Historia Técnica)
- **Frontend**: `lib/screens/main_screen.dart` integra `flutter_map` con capas de marcadores dinámicas.
- **Backend**: Endpoint `/api/works` devuelve la lista de proyectos con coordenadas geo-espaciales.

## 🧪 Pruebas de QA
1. **Filtro de Estado**: Seleccionar "Solo en ejecución" y verificar que desaparezcan los marcadores amarillos.
2. **Navegación**: Presionar un marcador y comprobar que el botón "Ver Detalles" lleve a la pantalla correcta del proyecto.

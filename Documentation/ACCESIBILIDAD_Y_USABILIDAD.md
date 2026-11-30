# Accesibilidad y Usabilidad — CivicWorks Argentina

**Estándar de Referencia:** WCAG 2.1 Nivel AA / Directrices Material Design 3  
**Plataforma:** Aplicación Móvil / Web CivicWorks  

---

## 1. Principios de Diseño para la Ciudadanía Argentina

1. **Inclusividad Plena:** Diseñada para ser utilizada por personas de todas las edades y niveles de alfabetización digital, incluyendo adultos mayores en comunidades rurales y centros urbanos densos.
2. **Contexto Cultural y Legal Local:** Terminología reconocible en español de Argentina (DNI, CUIT, pesos `$ ARS`, Comunas, Municipios, Partidos).
3. **Gratuidad del Ejercicio Democrático:** El voto y la auditoría son derechos ciudadanos y jamás exigen desembolsos o pasos de pago forzados.

---

## 2. Directrices de Accesibilidad Implementadas

### A. Elementos Semánticos para Lectores de Pantalla (TalkBack / VoiceOver)
- Toda la barra de navegación principal (`MainNavScreen`) implementa etiquetas semánticas explícitas:
  - `Mapa`: "Explorar mapa interactivo de obras públicas"
  - `Obras`: "Listado de obras públicas y propuestas"
  - `Debate`: "Canales de debate ciudadano y asamblea"
  - `Perfil`: "Perfil de usuario y configuración cívica"
- Los íconos cuentan con estados diferenciados de contorno y relleno (`outline` vs `filled`) para usuarios con dificultades de discernimiento cromático.

### B. Tamaño de Objetivos Táctiles (Touch Target Sizes)
- Conforme a la pauta WCAG 2.5.5 y Material 3, los botones de acción principal, pestañas de navegación y selectores de formulario cumplen con el mínimo de **48x48 dp**, evitando pulsaciones accidentales.

### C. Contraste de Colores
- La paleta principal (Azul institucional argentino `#0D47A1` y Celeste bandera `#29B6F6`) mantiene una relación de contraste superior a **4.5:1** contra fondos blancos o neutros, garantizando legibilidad ante luz solar directa.

### D. Navegación con Migas de Pan (Breadcrumbs)
- En enlaces profundos (`/discussion`, vistas de proyecto), el componente `BreadcrumbsWidget` muestra la ruta jerárquica: `Inicio > Obras > [Nombre de Obra]`, permitiendo retroceder de manera predecible sin depender exclusivamente del botón físico del dispositivo.

---

## 3. Experiencia en Formularios y Validación en Tiempo Real

- **Edición de Perfil:**
  - El selector de localidad actualiza automáticamente la **Tarjeta Censal INDEC**, mostrando población y hogares para brindar transparencia demográfica inmediata.
  - Campos con ayuda contextual explicativa (ej. *"CUIT de la empresa con o sin guiones"*).
- **Validación Guiada:**
  - Los mensajes de error describen la causa y la acción correctiva (ej. *"DNI inválido: debe tener 7 u 8 dígitos numéricos"*).

---

## 4. Matriz de Cumplimiento WCAG 2.1 AA

| Criterio | Nombre | Estado | Implementación en CivicWorks |
|---|---|---|---|
| 1.1.1 | Contenido no textual | ✅ Cumplido | Semantics y tooltips en íconos e imágenes de avance de obra |
| 1.3.1 | Información y relaciones | ✅ Cumplido | Encabezados jerárquicos (H1, H2) y formularios estructurados |
| 1.4.3 | Contraste mínimo | ✅ Cumplido | Ratios > 4.5:1 en textos estándar y botones |
| 2.1.1 | Teclado / Navegabilidad | ✅ Cumplido | Foco de pestañas y botones accesible por periféricos |
| 2.4.4 | Propósito del enlace | ✅ Cumplido | Breadcrumbs y enlaces descriptivos contextuales |
| 2.5.5 | Tamaño del objetivo | ✅ Cumplido | Áreas de toque >= 48x48 dp en navegación y formularios |
| 3.3.1 | Identificación de errores | ✅ Cumplido | Mensajes claros en validación de DNI, CUIT y montos |
| 3.3.2 | Etiquetas o instrucciones | ✅ Cumplido | Placeholders y label text presentes en cada input |

---

## 5. Próximas Mejoras de Usabilidad (Roadmap)

1. **Modo Alto Contraste:** Selector para aumentar bordes e intensificar fondos oscuros.
2. **Soporte Offline PWA:** Consulta de obras guardadas en caché local para zonas rurales con conectividad intermitente.
3. **Dictado por Voz:** Asistente accesible para ciudadanos con movilidad reducida al redactar propuestas de obras.

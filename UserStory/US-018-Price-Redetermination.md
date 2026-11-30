# US-018 — Redeterminación de Precios (Ley 13.064 / CAC-INDEC)

**ID:** US-018  
**Épica:** Gestión de Contratos de Obra Pública  
**Prioridad:** 🟠 ALTA  
**Estado:** ✅ Implementada (Sprint GST-8)  
**Estimación:** 3 Story Points  

---

## Historia de Usuario

**Como** empresa constructora ejecutando una obra pública,  
**quiero** poder solicitar una redeterminación de precios cuando la inflación impacta mis costos,  
**para que** el proyecto pueda completarse sin quebranto económico, de acuerdo a lo establecido por la Ley 13.064 de Obra Pública Nacional.

---

## Marco Legal

- **Ley 13.064** (Obra Pública Nacional, Argentina): Regula las contrataciones y contempla el reajuste ante variaciones extraordinarias de costos.
- **Decreto 691/2016** y normativa complementaria: Régimen de redeterminación de precios.
- **Índices CAC**: Cámara Argentina de la Construcción.
- **Índices INDEC**: Instituto Nacional de Estadística y Censos (ICC, IPC).

---

## Criterios de Aceptación

### CA-1: Empresa puede solicitar cambio durante ejecución
```
DADO QUE una empresa está ejecutando un hito activo
CUANDO accede al diálogo "Redeterminación / Solicitud de Cambio"
ENTONCES puede ingresar:
  - Nuevo monto propuesto (en $ ARS)
  - Nueva fecha estimada de finalización
  - Justificación textual (con referencia a índice CAC/INDEC)
```

### CA-2: El diálogo muestra contexto legal
```
DADO QUE se abre el diálogo de cambio
ENTONCES el título indica "Redeterminación / Solicitud de Cambio"
Y figura el texto de referencia: "Ley 13.064 · Índices CAC-INDEC"
Y el campo de monto muestra prefijo "$ ARS"
```

### CA-3: Ciudadanos votan el cambio con quórum escalonado
```
DADO QUE la empresa envió una solicitud de cambio
CUANDO los ciudadanos votan (a favor o en contra)
ENTONCES se requiere el quórum de calculateValidationVotes(population) para aprobar o rechazar
```

### CA-4: Cambio rechazado mantiene contrato original
```
DADO QUE el quórum rechaza la solicitud de cambio
ENTONCES el proyecto continúa con el monto y fecha contractuales originales
Y se registra el voto de rechazo en el historial
```

### CA-5: Moneda en pesos argentinos
```
DADO QUE se muestran montos en cualquier pantalla de obra
ENTONCES el prefijo es siempre "$ ARS" y el formato es numérico sin decimales
(ej: "$ ARS 1.250.000")
```

---

## Implementación Técnica

**Frontend:** `project_discussion_screen.dart`
- Diálogo `_showChangeRequestDialog()` con contexto legal
- Prefijo de moneda: `$ ARS`
- Título: "Redeterminación / Solicitud de Cambio"

**Backend:** `PublicWorkService.java`
- `voteChangeRequest()` usa `calculateValidationVotes()`

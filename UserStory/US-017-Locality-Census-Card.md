# US-017 — Tarjeta Censal en Tiempo Real al Seleccionar Localidad

**ID:** US-017  
**Épica:** Perfil de Ciudadano y Contexto Demográfico  
**Prioridad:** 🟠 ALTA  
**Estado:** ✅ Implementada (Sprint GST-8)  
**Estimación:** 2 Story Points  

---

## Historia de Usuario

**Como** ciudadano completando mi perfil,  
**quiero** ver información demográfica de mi localidad al seleccionarla,  
**para que** entienda el contexto de mi comunidad y confíe en que el sistema usa datos reales del Censo 2022.

---

## Criterios de Aceptación

### CA-1: Tarjeta censal aparece al seleccionar localidad
```
DADO QUE el ciudadano selecciona una localidad del dropdown
CUANDO la API devuelve datos con population y housingUnits
ENTONCES aparece una tarjeta informativa con:
  - Nombre de la localidad
  - Población total (INDEC Censo 2022)
  - Unidades habitacionales
  - Código INDEC (codgl)
```

### CA-2: Tarjeta desaparece si se deselecciona
```
DADO QUE la tarjeta censal está visible
CUANDO el ciudadano cambia de provincia (limpiando localidad)
ENTONCES la tarjeta desaparece
```

### CA-3: Datos correctos para Buenos Aires / CABA
```
DADO QUE el ciudadano selecciona "Ciudad Autónoma de Buenos Aires"
ENTONCES la tarjeta muestra:
  - Población: ≈ 3.121.707 hab.
  - codgl: 02000 (código INDEC)
```

### CA-4: Fallback si no hay datos
```
DADO QUE una localidad no tiene datos de población (NULL en DB)
ENTONCES la tarjeta no se muestra (no rompe la UI)
```

---

## Implementación Técnica

**Backend:** `WorkController.java` — `GET /api/works/localities`
- Devuelve: `codgl`, `cityName`, `name`, `population`, `housingUnits`

**Frontend:** `edit_profile_screen.dart`
- `_rawLocalities` — lista que almacena respuesta completa de la API
- `_selectedLocalityDemographics` — mapa con datos del censo para la localidad seleccionada
- Widget `_buildCensusCard()` — renderiza la tarjeta con `Card` + `ListTile`

---

## Mockup UI

```
┌─────────────────────────────────────────────────────┐
│  📍 Datos de tu localidad (INDEC Censo 2022)        │
│                                                     │
│  🏙 San Miguel de Tucumán                          │
│  👥 Población: 548.866 hab.                        │
│  🏠 Unidades habitacionales: 189.203               │
│  🔢 Código INDEC: 90084                            │
└─────────────────────────────────────────────────────┘
```

# Changelog — Sprint GST-8: Calibración Demográfica Argentina
**Fecha:** Octubre / Noviembre 2026  
**Rama:** `gst-7/feat-mejorar-navegacion`  
**Estado:** ✅ IMPLEMENTADO Y VERIFICADO

---

## Resumen Ejecutivo

Este sprint focalizó en adaptar CivicWorks a la realidad socioeconómica argentina, reemplazando quórums irreales con un modelo escalonado basado en datos del Censo INDEC 2022, incorporando validación fiscal AFIP/ARCA (DNI y CUIT Módulo 11), y sincronizando el flujo de datos entre backend y frontend.

---

## 🔴 Cambios Críticos

### [BACKEND] Quórum Cívico Escalonado — `PublicWorkService.java`

**Problema:** El quórum plano del 5% de la población exigía >90.000 votos en La Matanza y >150.000 en CABA — completamente inviable para plataformas cívicas.

**Solución:** Se implementaron dos métodos de cálculo escalonado:

```java
private long calculateTargetVotes(long population)
private long calculateValidationVotes(long population)
```

**Escala de quórum adoptada (basada en participación cívica e INDEC):**

| Tamaño de Localidad | Rango de Votos Requeridos |
|---|---|
| Pueblos < 2.000 hab. | 5 a 100 votos |
| Municipios < 20.000 hab. | 15 a 300 votos |
| Ciudades < 100.000 hab. | 50 a 500 votos |
| Ciudades intermedias < 500.000 hab. | 100 a 1.000 votos |
| Metrópolis > 500.000 hab. | 250 a 1.500 votos (tope barrial) |

**Afecta:** `voteForBudgetProposal`, `voteMilestoneValidation`, `voteValidation`, `voteChangeRequest`.

---

### [BACKEND] Sincronización completa de `ProjectDTO.java`

**Problema:** Varios endpoints devolvían la entidad cruda (`PublicWorkProject`) sin `targetVotes`, `targetPopulation`, ni `currentMilestoneIndex`. El frontend no podía mostrar el progreso real.

**Cambios:**
- Agregado campo `int currentMilestoneIndex`.
- Agregado constructor overloaded `fromEntity(p, targetPopulation, targetVotes)`.
- `currentMilestoneIndex` propagado en `fromEntity()` y `toEntity()`.

**Endpoints corregidos en `WorkController.java`:**
- `GET /api/works` → `getAll()` ahora usa `toProjectDto()` helper.
- `GET /api/works/my` → `getMyProposals()` enriquecido.
- `GET /api/works/search` → `search()` enriquecido.
- `GET /api/works/geo` → `geoSearch()` enriquecido.
- `GET /api/works/{id}/context` → usa `workService.calculateTargetVotes(pop)`.
- `GET /api/works/localities` → devuelve `codgl`, `cityName`, `name`, `population`, `housingUnits`.

---

### [BACKEND] Validación Fiscal AFIP/ARCA — `AuthService.java`

**Problema:** No había validación de identidad argentina en el registro.

**Implementación:**

```java
boolean isValidDni(String dni)   // 7 u 8 dígitos numéricos
boolean isValidCuit(String cuit) // Algoritmo Módulo 11 oficial AFIP
```

**Algoritmo CUIT Módulo 11:** Multiplicadores `[5,4,3,2,7,6,5,4,3,2]` aplicados a los primeros 10 dígitos, resto de división por 11, dígito verificador derivado según tabla oficial AFIP.

**Mensajes de error en español:** Integrados en `register()` con respuestas HTTP 400 descriptivas.

---

## 🟠 Cambios Importantes

### [FRONTEND] Pantalla de Perfil con Tarjeta Censal en Tiempo Real — `edit_profile_screen.dart`

- Lista `_rawLocalities` almacena respuesta completa de la API (incluye `codgl`, `housingUnits`).
- Al seleccionar localidad, `_selectedLocalityDemographics` se actualiza mostrando:
  - Población (INDEC Censo 2022)
  - Unidades habitacionales
  - Código INDEC (`codgl`)
- Lookup corregido para usar clave `cityName` (la API devuelve `cityName`, no solo `name`).

### [FRONTEND] Contexto Legal Argentino en Discusión de Proyecto — `project_discussion_screen.dart`

- Diálogo de solicitud de cambio renombrado: **"Redeterminación / Solicitud de Cambio"**.
- Referencia explícita a **Ley 13.064** de Obra Pública Nacional.
- Índices **CAC-INDEC** mencionados como base de redeterminación de precios.
- Moneda unificada a `$ ARS` (Peso Argentino).
- Barra de progreso de validación usa `targetVotes` del DTO.

---

## 🟢 Limpieza y Mantenimiento

### [FRONTEND] Eliminación de Pantallas Obsoletas

| Archivo eliminado | Motivo |
|---|---|
| `frontend/lib/screens/home_screen.dart` | Tenía lógica de "Votar = pagar $1.000 ARS via MercadoPago" — Inconsistencia crítica con derecho cívico libre |
| `frontend/lib/screens/project_feed_screen.dart` | Código muerto, nunca registrado en el router |

### [FRONTEND] Tests actualizados — `edit_profile_screen_test.dart`

- Agregado `scrollUntilVisible` para campos que quedan fuera del viewport en tests.
- 22/22 tests pasando ✅.

---

## 📊 Resultados de Verificación

| Suite | Resultado |
|---|---|
| Backend `mvn test` | ✅ 60/60 pasando |
| Frontend `flutter test` | ✅ 22/22 pasando |
| `flutter analyze` | ✅ 0 errores, 0 advertencias |
| Census DB | ✅ 2.291 localidades de 24 jurisdicciones (INDEC Censo 2022) |

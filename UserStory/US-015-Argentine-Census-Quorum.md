# US-015 — Quórum Cívico Escalonado basado en Censo INDEC 2022

**ID:** US-015  
**Épica:** Gobernanza Democrática Argentina  
**Prioridad:** 🔴 CRÍTICA  
**Estado:** ✅ Implementada (Sprint GST-8)  
**Estimación:** 5 Story Points  

---

## Historia de Usuario

**Como** ciudadano argentino en una localidad pequeña o mediana,  
**quiero** que el sistema requiera una cantidad razonable de votos para activar un proyecto,  
**para que** pueda participar efectivamente en la vida cívica de mi comunidad sin necesitar decenas de miles de firmas imposibles de conseguir.

---

## Contexto y Problema

El sistema original requería el 5% de la población censada para activar un proyecto. Esto producía:

| Localidad | Población INDEC | Votos Requeridos (5%) | Viabilidad |
|---|---|---|---|
| Pueblo San Pedro, Misiones | 3.500 hab. | 175 votos | ✅ Viable |
| Rawson, Chubut | 35.000 hab. | 1.750 votos | ⚠️ Difícil |
| Rosario, Santa Fe | 1.050.000 hab. | 52.500 votos | ❌ Inviable |
| La Matanza, PBA | 1.800.000 hab. | 90.000 votos | ❌ Imposible |
| CABA | 3.100.000 hab. | 155.000 votos | ❌ Imposible |

El quórum plano viola el principio de accesibilidad cívica en ciudades grandes.

---

## Criterios de Aceptación

### CA-1: Cálculo dinámico por población
```
DADO QUE existe un proyecto en una localidad con población X
CUANDO un ciudadano vota por una propuesta de presupuesto
ENTONCES el sistema consulta calculateTargetVotes(X) para determinar el quórum
```

### CA-2: Escala de quórum correcta
```
DADO QUE la localidad tiene población P
ENTONCES el quórum de activación es:
  - P < 2.000:   min(5 + (P/40), 100)
  - P < 20.000:  min(15 + (P/100), 300)
  - P < 100.000: min(50 + (P/250), 500)
  - P < 500.000: min(100 + (P/600), 1000)
  - P >= 500.000: min(250 + (P/2000), 1500)
```

### CA-3: El quórum de validación de hitos usa la misma escala
```
DADO QUE un hito fue marcado como completado por la empresa
CUANDO los ciudadanos votan para validar
ENTONCES el sistema usa calculateValidationVotes(population) con los mismos rangos
```

### CA-4: El frontend muestra el progreso correcto
```
DADO QUE un proyecto tiene targetVotes = 300
CUANDO 150 ciudadanos han votado
ENTONCES la barra de progreso muestra 50% y texto "150 / 300 votos"
```

---

## Implementación Técnica

**Backend:** `PublicWorkService.java`
- `calculateTargetVotes(long population)` → quórum de activación
- `calculateValidationVotes(long population)` → quórum de validación de hitos
- Ambos métodos aplicados en: `voteForBudgetProposal`, `voteMilestoneValidation`, `voteValidation`, `voteChangeRequest`

**Frontend:** `project_discussion_screen.dart`
- Barra de progreso usa `project.targetVotes` del DTO
- Texto descriptivo en español

**DTO:** `ProjectDTO.java`
- Campo `targetVotes` poblado desde `WorkController.toProjectDto()`

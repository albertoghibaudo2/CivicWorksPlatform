# Reglas de Negocio y Lógica del Sistema CivicWorks

Este documento consolida las reglas de gobernanza, financiamiento y validación del ecosistema.

## 👥 Roles y Permisos

| Rol | Capacidades | Restricciones |
|:---|:---|:---|
| **Ciudadano** | Proponer proyectos, Patrocinar, Votar presupuestos, Validar hitos, Subir evidencias multimedia, Votar solicitudes de cambio. | No puede ejecutar obras, no puede votar en proyectos de otras localidades (si es LOCAL). |
| **Empresa** | Ofertar presupuestos (Bidding), Ejecutar hitos, Subir evidencias de obra, Solicitar cambios (presupuesto/fecha). | No puede votar en propuestas de presupuesto ni validar obras propias o ajenas. |

## 🏗 Ciclo de Vida de Proyectos y Hitos

### 1. Fase de Licitación (Bidding)
- El proyecto es propuesto por un ciudadano (sin presupuesto inicial).
- Las empresas envían `BudgetProposal` con un desglose de `ProposalMilestone`.
- Los ciudadanos votan por la propuesta que más les convenga.

### 2. Quórum de Activación (Modelo Escalonado INDEC 2022)
- **Regla**: Un proyecto se activa (pasa a `IN_PROGRESS`) cuando una propuesta alcanza el quórum de votos conforme a la escala demográfica de la localidad (basada en el Censo INDEC 2022).
- El quórum es calculado mediante `PublicWorkService.calculateTargetVotes(population)`:

| Tamaño de Localidad | Votos Requeridos |
|---|---|
| Pueblos < 2.000 hab. | 5 – 100 votos |
| Municipios < 20.000 hab. | 15 – 300 votos |
| Ciudades < 100.000 hab. | 50 – 500 votos |
| Ciudades intermedias < 500.000 hab. | 100 – 1.000 votos |
| Metrópolis > 500.000 hab. | 250 – 1.500 votos (tope barrial) |

- **Fundamento**: El modelo previo requería un 5% plano (>90.000 votos en municipios densos), lo que resultaba inviable para la participación ciudadana. El nuevo esquema garantiza representatividad barrial y factibilidad real.
- Una vez alcanzado el quórum, se formaliza el acuerdo y se asigna la empresa ejecutora.

### 3. Ejecución por Hitos (Fases)
- **Financiamiento**: El objetivo de recaudación (`budgetRequired`) se actualiza dinámicamente al monto del **hito actual**.
- **Evidencia**: Al terminar un hito, la empresa debe subir evidencia verificable (URL o multimedia).
- **Validación**: Los vecinos validan el hito cumplido. Se requiere el quórum de validación según `calculateValidationVotes(population)` para liberar los fondos.
- **Pago**: Al validar el hito, el monto se transfiere a la billetera (`walletBalance`) de la empresa.

## 🗺 Geofencing (Restricción Geográfica)
- Proyectos con `scope = LOCAL` restringen el voto y la validación a usuarios cuya `locality` coincida con la `zone` del proyecto.
- Se utiliza la base de datos del Censo 2022 (`LocalityDemographics`) para determinar el denominador de la población y calcular quórums.

## ⚖ Gobernanza y Solicitudes de Cambio (Redeterminación de Precios)
- Las empresas pueden proponer cambios en presupuesto o fechas durante la obra al amparo de la **Ley 13.064** y variaciones de índices **CAC-INDEC**.
- **Votación**: Los cambios deben ser aprobados por la comunidad bajo el quórum escalonado de validación (`calculateValidationVotes`).
- **Consenso**: Si se rechaza, el proyecto mantiene los valores contractuales originales.

# Manual de Usuario - Plataforma CivicWorks Argentina
**Guía Paso a Paso para Ciudadanos y Empresas Contratistas**  
*Edición 2026 - Conforme a Normativa Argentina de Obras Públicas*

---

## 👥 1. Perfiles de Usuario en la Plataforma

CivicWorks divide las funciones del ecosistema en dos grandes perfiles:

1. **Ciudadano (`CITIZEN`)**:
   - Residente de un barrio, municipio o paraje de la República Argentina.
   - Identificado con su DNI oficial.
   - Puede proponer obras, debatir en los canales comunales, votar libre y gratuitamente proyectos para su localidad y certificar los hitos de obra mediante inspección comunal.
2. **Empresa Constructora / Contratista (`COMPANY`)**:
   - Persona jurídica o unipersonal inscripta ante AFIP/ARCA con CUIT activo.
   - Puede ofertar en licitaciones públicas abiertas subiendo propuestas de pliego (`BudgetProposal`) con desglose de hitos técnicos y plazos en días.
   - Ejecuta las obras asignadas, sube evidencia fotográfica/documental y solicita redeterminación de costos conforme a la Ley 13.064 cuando las variaciones de insumos lo ameriten.

---

## 📱 2. Guía para el Ciudadano Argentino

### Paso 1: Registro con DNI y Localidad Censal
1. Abrí la app o el sitio web y pulsá en **"Registrarse"**.
2. Dejá desactivada la casilla de Empresa (por defecto sos Ciudadano).
3. Ingresá tu nombre completo, correo electrónico y contraseña.
4. En **Ubicación en Argentina**:
   - Elegí tu **Provincia** (ej. *Buenos Aires*, *Córdoba*, *Santa Fe*, *Mendoza*, etc.).
   - Elegí tu **Localidad o Municipio**: el listado está alimentado por las 2.291 localidades del **Censo INDEC 2022**.
   - Completá tu calle, altura, piso/departamento y código postal.
5. Ingresá tu **DNI** (7 u 8 números, sin puntos ni espacios). El sistema valida el formato argentino.
6. Hacé clic en **"REGISTRARSE"**. Recibirás un enlace de verificación en tu casilla de correo.

### Paso 2: Explorar Obras en el Mapa
1. En la barra inferior, seleccioná la pestaña **"Mapa"**.
2. Tocá el botón de GPS arriba a la derecha para centrar el mapa en tu barrio.
3. Podés filtrar las obras por su estado:
   - 🟡 **Propuesta**: Ideas vecinales que buscan apoyo de la comunidad.
   - 🔵 **En Financiamiento**: Obras con presupuesto aprobado en proceso de patrocinio.
   - 🟠 **En Ejecución**: Obras que ya están construyéndose en la vía pública.
   - 🟢 **Completada**: Obras terminadas y validadas por los propios vecinos.

### Paso 3: Proponer una Nueva Obra
1. Presioná el botón flotante circular **"+"** en el mapa o feed.
2. Ingresá el título de la obra (ej. *"Reparación de veredas y rampas de accesibilidad en Plaza Belgrano"*).
3. Seleccioná el alcance (*Municipal*, *Provincial* o *Nacional*).
4. Marcá el punto exacto en el mapa interactivo.
5. Presioná **"PUBLICAR"**. El proyecto se compartirá con todos los vecinos de tu localidad.

### Paso 4: Votar Presupuestos de Empresas
1. Entrá a una obra en estado `PROPOSED`.
2. Revisá las propuestas que presentaron las constructoras locales. Podrás ver el monto total en `$ ARS`, el plazo y el desglose de hitos.
3. Votá la propuesta que te parezca más seria, transparente y conveniente.
4. **Votar es 100% gratuito**: no se cobra ningún cargo para emitir tu voto como residente.

### Paso 5: Certificación Vecinal de Hitos (Smart Contract)
1. Cuando la constructora finalice una etapa (ej. excavación o pavimentación), subirá una foto como prueba de avance.
2. Como vecino, inspeccioná la foto o pasá por la obra.
3. Si la obra está bien hecha, pulsá **"CONFORME"**. Si observás vicios constructivos, rajaduras o atraso, pulsá **"DUDAS"**.
4. Al juntar los votos vecinales requeridos por el quórum de tu localidad, el Smart Contract libera automáticamente el pago del hito a la empresa.

---

## 🏢 3. Guía para Empresas Constructoras

### Paso 1: Registro Fiscal y Validación de CUIT
1. En la pantalla de registro, activá el interruptor **"¿Registrarse como Empresa?"**.
2. Ingresá la **Razón Social** de la constructora.
3. Ingresá el **CUIT de 11 dígitos** (ej. `30-71234567-8`). El sistema aplica la verificación algorítmica de **Módulo 11 de AFIP/ARCA**.
4. Completá el domicilio de la sede, provincia y localidad.
5. En la sección de perfil podrás indicar:
   - Condición fiscal: *Responsable Inscripto*, *Monotributo*, *Exento*.
   - Rubro: *Construcción de Edificios*, *Obras Viales y Pavimentación*, *Redes de Agua y Saneamiento*, etc.
   - Dotación de personal y experiencia previa.

### Paso 2: Presentar Propuestas de Presupuesto (Licitación)
1. En el feed de obras, localizá proyectos en fase `PROPOSED`.
2. Presioná el botón **"PRESENTAR PROPUESTA"**.
3. Ingresá el presupuesto total cotizado en `$ ARS` y detallá los hitos de obra:
   - Nombre de cada hito (ej. *1. Movimiento de suelos*, *2. Estructura de hormigón*, *3. Terminaciones*).
   - Porcentaje de ponderación de cada etapa (la suma debe totalizar 100%).
   - Plazo estimado en días corridos.
4. Presioná **"ENVIAR PROPUESTA"**. Tu pliego quedará visible para la votación vecinal.

### Paso 3: Carga de Evidencias de Hito
1. Una vez adjudicada la obra e iniciada (`IN_PROGRESS`), ingresá al panel del proyecto.
2. Al concluir el hito actual, hacé clic en **"SUBIR EVIDENCIA & FINALIZAR HITO"**.
3. Adjuntá el enlace de la fotografía o informe técnico de avance de obra.
4. El hito pasará a estado `VALIDATING` para que los vecinos emitan su certificación.

### Paso 4: Solicitud de Redeterminación de Precios (Ley 13.064)
1. Ante variaciones significativas en los costos de insumos básicos (cemento, asfalto, hierro, salarios UOCRA), hacé clic en **"SOLICITAR CAMBIO"**.
2. Podés elegir:
   - *Redeterminación de Costos (Presupuesto)*: nuevo monto total en `$ ARS`.
   - *Prórroga de Plazo (Fecha)*: nueva fecha estimada fundamentada por clima o demoras de provisión.
   - *Ambos*.
3. Justificá la variación invocando los índices oficiales del INDEC (ICC) o de la Cámara Argentina de la Construcción.
4. Los vecinos evaluarán y votarán la adecuación presupuestaria en asamblea digital comunal.


---

## 🔐 Cuentas de Acceso Rápido para Pruebas (Demo)

Para probar la plataforma inmediatamente sin tener que registrar un usuario nuevo:

| Rol | Correo Electrónico | Contraseña | DNI / CUIT | Localidad |
|---|---|---|---|---|
| 👤 **Ciudadana** | `maria.fernandez@citizen.com` | `Vecina2025!` | DNI: `30123456` | La Plata, Buenos Aires |
| 🏢 **Empresa Constructora** | `contacto@austral.com.ar` | `Empresa2025!` | CUIT: `30-11223344-5` | La Plata, Buenos Aires |

> [!TIP]
> Si deseas crear un nuevo usuario ciudadano o empresa desde la app, recuerda que el sistema valida en tiempo real:
> - **DNI:** Debe tener 7 u 8 dígitos numéricos válidos.
> - **CUIT:** Debe cumplir con el algoritmo Módulo 11 de AFIP/ARCA (ej: `30-11223344-5`).

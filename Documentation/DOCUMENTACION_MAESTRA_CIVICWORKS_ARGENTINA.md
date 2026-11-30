# Documentación Maestra: Plataforma CivicWorks Argentina
**Auditoría y Gestión Cívica de Obras Públicas con Smart Contracts**  
*Autor: Super Mega Desarrollador Arquitecto & Lead Civic Tech Engineer*  
*Versión: 2.0 - Octubre 2026*  
*Ámbito Geográfico: República Argentina (Censo INDEC 2022 / AFIP-ARCA / Ley 13.064)*

---

## 🏛️ 1. Arquitectura Técnica del Sistema

### 1.1 Diagrama de Arquitectura Global

```mermaid
graph TD
    subgraph "Cliente (Frontend Flutter 3 / Dart)"
        Mobile["📱 App Móvil (Android/iOS)"]
        Web["💻 App Web (Chrome/Firefox/Edge)"]
        BLoC["State Management (Provider/ChangeNotifier)"]
        L10n["Localización & Demografía INDEC"]
        A11y["Accesibilidad WCAG 2.1 AA (Semantics)"]
    end

    subgraph "Seguridad & Gateway (Spring Cloud Gateway 8085)"
        Sec["Spring Security 6 + JWT Stateless"]
        RateLimit["Resilience4j Circuit Breaker & Fallback"]
        CORS["CORS Filter & Strict Origin Mapping"]
    end

    subgraph "Backend Core (Spring Boot 3.1.5 / Java 17 - Puerto 8081)"
        AuthCtrl["AuthController (DNI / CUIT Módulo 11 AFIP)"]
        WorkCtrl["WorkController (Obras, DTOs & Licitaciones)"]
        MilestoneCtrl["MilestoneController (Hitos & Certificación)"]
        PayCtrl["PaymentController (MercadoPago SDK)"]
        ProfileCtrl["ProfileController (Perfil Ciudadano/Empresa)"]
        
        PublicWorkSvc["PublicWorkService (Quórum Escalonado INDEC)"]
        SmartContract["Smart Contract Engine (Escrow & Release)"]
    end

    subgraph "Capa de Datos & Mensajería (Docker Engine)"
        MySQL[("MySQL 8.0 (3307): 2.291 Localidades INDEC + Obras")]
        Redis[("Redis 7.0 (6379): Chat Comunal & Caché de Muro")]
        Kafka[("Apache Kafka 7.4 (9092): Eventos de Proyectos")]
        Elastic[("Elasticsearch 8.10 (9200): Búsqueda Geoespacial")]
    end

    Mobile --> BLoC
    Web --> BLoC
    BLoC --> A11y
    BLoC --> Sec
    Sec --> RateLimit
    RateLimit --> WorkCtrl & AuthCtrl & MilestoneCtrl & PayCtrl & ProfileCtrl
    WorkCtrl --> PublicWorkSvc
    MilestoneCtrl --> PublicWorkSvc
    PublicWorkSvc --> SmartContract
    PublicWorkSvc --> MySQL & Redis & Kafka & Elastic
```

---

## 📋 2. Matriz de Requerimientos del Sistema

### 2.1 Requerimientos Funcionales (RF)

| ID | Nombre | Descripción | Regla de Negocio / Marco Argentino |
|---|---|---|---|
| **RF-01** | Registro Diferenciado | Permite registrar usuarios como `CITIZEN` (Ciudadano) o `COMPANY` (Empresa constructora). | Ciudadano: DNI (7-8 dígitos). Empresa: CUIT (11 dígitos, Módulo 11 AFIP con prefijos 30, 33, 34, 20, 27). |
| **RF-02** | Localización Censal | Selección obligatoria de Provincia y Localidad vinculada al **Censo INDEC 2022** (2.291 localidades oficiales). | Base de datos precargada en `locality_demographics`. Prohibición de texto libre en jurisdicciones. |
| **RF-03** | Propuesta Ciudadana de Obra | Cualquier ciudadano con DNI validado puede proponer una obra vecinal geolocalizada en el mapa. | Nace en estado `PROPOSED` con 1 patrocinador inicial (el proponente). |
| **RF-04** | Licitación Abierta (Pliegos) | Empresas constructoras con CUIT verificado presentan ofertas (`BudgetProposal`) con desglose de hitos (`ProposalMilestone`). | Solo empresas activas pueden cotizar. Cada hito tiene porcentaje (0-100%), presupuesto en `$ ARS` y plazo en días. |
| **RF-05** | Votación Vecinal Gratuita | Los vecinos votan la propuesta constructiva que prefieren para su barrio. | **100% gratuita**. Control estricto de geofencing (solo votan residentes de la localidad/zona para proyectos `LOCAL`). |
| **RF-06** | Quórum Cívico Escalonado | Activación automática del contrato inteligente al alcanzar el umbral de firmas/votos según escala demográfica. | Parajes (<2k hab.): 5-100 votos; Medianos (<20k hab.): 15-300; Intermedios (<100k hab.): 50-500; Metrópolis (>500k hab.): 250-1500 votos. |
| **RF-07** | Certificación Vecinal de Hitos | Al terminar cada etapa, la empresa sube evidencia fotográfica/documental y los vecinos votan "Conforme" o "Dudas". | Si el quórum vecinal valida positivamente, el sistema transfiere los fondos del hito de la cuenta en custodia (*Escrow*) a la billetera de la empresa. |
| **RF-08** | Redeterminación de Precios | Solicitud formal de adecuación presupuestaria o de plazos por inflación o contingencias. | Ajustado al régimen de la **Ley 13.064** y decretos de redeterminación (índices INDEC / Cámara Argentina de la Construcción). Votado por vecinos. |
| **RF-09** | Patrocinio / Crowdfunding | Financiamiento voluntario vecinal o empresarial vía **MercadoPago**. | Generación de Checkout Preference oficial en pesos argentinos (`$ ARS`). Verificación por Webhooks. |

### 2.2 Requerimientos No Funcionales (RNF)

1. **Accesibilidad Universal (WCAG 2.1 Nivel AA)**:
   - Área táctil mínima de 48x48 dp en todos los botones y controles interactivos.
   - Relación de contraste de color superior a 4.5:1 para texto normal y 3.0:1 para elementos gráficos y títulos grandes.
   - Soporte completo para lectores de pantalla (*TalkBack* en Android, *VoiceOver* en iOS, *NVDA/JAWS* en Web) mediante etiquetas semánticas (`Semantics`).
2. **Seguridad y Confidencialidad**:
   - Autenticación mediante tokens JWT cifrados con clave secreta HMAC-SHA256 de alta entropía.
   - Contraseñas hasheadas mediante BCrypt (cost factor 10).
   - Protección contra inyecciones SQL (Spring Data JPA parameterized queries) y ataques CSRF/XSS.
3. **Resiliencia y Disponibilidad**:
   - Circuit Breakers (Resilience4j) con fallback automático de Elasticsearch a MySQL fulltext index si el clúster de búsqueda está bajo mantenimiento.
   - Tiempos de respuesta inferiores a 200 ms para consultas de feed y mapa local.

---

## 🎯 3. Casos de Uso Formales

### Caso de Uso CU-01: Registro y Validación Fiscal de Empresa Constructora
* **Actor Principal**: Representante Legal de Empresa Contratista.
* **Precondiciones**: La empresa cuenta con personería jurídica, CUIT activo ante AFIP/ARCA y domicilio legal en Argentina.
* **Flujo Principal**:
  1. El usuario abre CivicWorks y selecciona "Registrarse".
  2. Activa el selector: "¿Registrarse como Empresa?".
  3. Ingresa Razón Social, Email corporativo, Contraseña segura.
  4. Selecciona la Provincia (ej. *Santa Fe*) y el Municipio del Censo 2022 (ej. *Rosario*).
  5. Ingresa Domicilio comercial (Calle y Altura, Piso/Depto, Código Postal).
  6. Ingresa el **CUIT** (ej. `30-71234567-8`). El validador Módulo 11 verifica prefijo y dígito verificador.
  7. Selecciona la condición fiscal ante AFIP (ej. *Responsable Inscripto*) y rubro de obra.
  8. Presiona "REGISTRARSE". El backend valida el CUIT y crea la cuenta en estado pendiente de verificación.
* **Flujos Alternativos**:
  - *CUIT Inválido*: El sistema marca el campo en rojo: "CUIT inválido. Verifique el formato y dígito verificador AFIP". El botón de envío permanece bloqueado.
  - *Email ya registrado*: Notificación modal informando que la cuenta ya existe y ofrece recuperar contraseña.

---

### Caso de Uso CU-02: Certificación Vecinal de Hito de Obra
* **Actor Principal**: Ciudadano Residente en la Localidad.
* **Actores Secundarios**: Empresa Ejecutora, Smart Contract Engine.
* **Precondiciones**: La obra está en estado `IN_PROGRESS`. La empresa subió la evidencia fotográfica del hito actual.
* **Flujo Principal**:
  1. La empresa ejecutora marca el hito como finalizado adjuntando enlace/foto de la obra concluida.
  2. El hito pasa a estado `VALIDATING`. El sistema notifica al canal comunal de vecinos.
  3. El ciudadano abre la app, ingresa al detalle de la obra y observa la foto de evidencia.
  4. Presiona el botón verde **"CONFORME"** (o rojo **"DUDAS"** si detecta deficiencias).
  5. El sistema registra el voto del vecino asegurando dedup (1 voto por persona).
  6. Al alcanzarse la meta de validación comunal calculada según el Censo INDEC, el Smart Contract ejecuta el pago liberando el presupuesto en garantía hacia la cuenta de la empresa.
  7. La obra avanza automáticamente al siguiente hito planificado.

---

## 📱 4. Manual de Uso Integral (Con Guía Visual de UI)

### 4.1 Pantalla Principal: Mapa Cívico Barrial (`MapHomeScreen`)

```
+-----------------------------------------------------------+
| [O] CivicWorks Argentina                   [Buscar] [GPS] |
+-----------------------------------------------------------+
| Filtros: [Todas] [🟡 Propuesta] [🟠 En Obra] [🟢 Finalizada]|
+-----------------------------------------------------------+
|                                                           |
|             \           ^               /                 |
|              \      [🟠 Bacheo Av. Pellegrini]            |
|               \         |             /                   |
|                \        v            /                    |
|       [🟡 Plaza Echesortu]          /                     |
|                                [🟢 Escuela N° 45]         |
|                                                           |
|               +-----------------------------+             |
|               |  Plaza Barrio Echesortu    |             |
|               |  Rosario, Santa Fe          |             |
|               |  Presupuesto: $12.500.000   |             |
|               |  [VER DETALLE Y VOTAR ->]   |             |
|               +-----------------------------+             |
+-----------------------------------------------------------+
|   [🗺️ Mapa]     [🏗️ Obras]     [💬 Debate]     [👤 Perfil]  |
+-----------------------------------------------------------+
```
* **Uso para el Ciudadano**:
  - Al abrir la app, el mapa se centra automáticamente en su posición GPS mediante OpenStreetMap.
  - Los pines tienen código de colores intuitivo: Amarillo = Idea en debate; Azul = En recaudación; Naranja = Obra en construcción; Verde = Obra finalizada y certificada.
  - Al tocar un pin se abre una tarjeta con el presupuesto en `$ ARS` y acceso a la discusión barrial.

---

### 4.2 Pantalla de Discusión y Certificación de Obra (`ProjectDiscussionScreen`)

```
+-----------------------------------------------------------+
| <- Volver | Inicio > Obras > Bacheo Pellegrini    [Buscar]|
+-----------------------------------------------------------+
| ESTADO: EN EJECUCIÓN (HITO 2 DE 4: HORMIGONADO)           |
| Recaudación: $18.500.000 ARS / $18.500.000 ARS   (100%)    |
| [████████████████████████████████████████████████]         |
+-----------------------------------------------------------+
| 🔒 Escrow: Pagado $8.200.000 ARS / En Garantía $10.300.000|
| Hitos: [✓ Hito 1: Demolición] [⚡ Hito 2: Losa] [○ Hito 3] |
+-----------------------------------------------------------+
| 📸 Evidencia Subida por Constructora del Litoral S.A.     |
| [ Foto de Losa de Hormigón H-30 con geotag de Rosario ]   |
| Certificación Vecinal: 84 Votos Positivos (Meta: 125)     |
| [██████████████████████░░░░░░░░░░░] 67%                   |
|                                                           |
|       [ 👍 CONFORME ]            [ 👎 DUDAS / QUEJA ]     |
+-----------------------------------------------------------+
| [CANAL VECINAL]                    [CANAL OFICIAL AUDITOR]|
| Vecina Silvia (Echesortu): "Ayer pasé y fraguó muy bien"  |
| Ing. Marcos (Empresa): "Completamos los 150m de calzada"  |
+-----------------------------------------------------------+
| [Escribe un mensaje o adjunta foto vecinal...]     [Enviar]
+-----------------------------------------------------------+
```

---

### 4.3 Pantalla de Carga y Edición de Datos (`EditProfileScreen`)

```
+-----------------------------------------------------------+
| <- Volver          Datos del Ciudadano / Empresa          |
+-----------------------------------------------------------+
| 🏢 Perfil de Empresa Constructora / Contratista           |
| Razón Social: Constructora del Litoral S.A.               |
| CUIT (AFIP/ARCA): 30-71234567-8                   [Válido]|
+-----------------------------------------------------------+
| 📍 Jurisdicción Censal Oficial (INDEC 2022):              |
| Provincia: [ Santa Fe                                  v] |
| Localidad: [ Rosario                                   v] |
|                                                           |
| +-------------------------------------------------------+ |
| | ✓ Datos Censo INDEC 2022:                             | |
| | 👥 Población: 1.342.619 hab.  |  🏠 Viviendas: 512.430 | |
| | Código Oficial INDEC: 82084010                        | |
| +-------------------------------------------------------+ |
|                                                           |
| Domicilio Legal: [ Av. Pellegrini 1520                  ] |
| Piso / Depto:    [ 4° B       ]  C.P.: [ S2000         ] |
+-----------------------------------------------------------+
| 💼 Actividad y Condición Tributaria:                      |
| Condición AFIP: [ Responsable Inscripto                v] |
| Rubro Principal: [ Pavimentación y Obra Vial           v] |
| Cantidad de Empleados: [ 45                             ] |
+-----------------------------------------------------------+
|          [ 💾 GUARDAR DATOS EN CIVICWORKS ]               |
+-----------------------------------------------------------+
```

---

## 🗄️ 5. Datos Censales INDEC 2022 en MySQL

La base de datos MySQL local (`civic_mysql_db` en puerto 3307) contiene cargadas **2.291 localidades oficiales** de toda la República Argentina:

```sql
SELECT province_name, count(*) as localidades, sum(total_population) as poblacion_total
FROM locality_demographics
GROUP BY province_name
ORDER BY localidades DESC;
```

* **Distribución de Cobertura Nacional**:
  - **Buenos Aires**: 618 localidades.
  - **Córdoba**: 427 localidades y comunas.
  - **Santa Fe**: 365 localidades y municipios.
  - **Entre Ríos**: 166 juntas y municipios.
  - **Mendoza**: 98 distritos censales.
  - **CABA**: Comunas unificadas con 3.121.707 habitantes.
  - Cobertura completa de las **24 jurisdicciones argentinas** (incluyendo Tierra del Fuego, Islas del Atlántico Sur y Antártida).

---

## 🔬 6. Plan de Verificación y Testing Automatizado

### 6.1 Resultados de la Suite Automatizada

```
+-----------------------------------------------------------+
| RESULTADO DE LAS PRUEBAS AUTOMATIZADAS                    |
+-----------------------------------------------------------+
| Backend (Spring Boot 3 / JUnit 5 / Mockito):              |
|   ✓ Total de Tests: 60                                    |
|   ✓ Pasaron: 60 / 60 (100% SUCCESS)                       |
|   ✓ Tiempo de Ejecución: 22.71 segundos                   |
|                                                           |
| Frontend (Flutter 3 / flutter test):                      |
|   ✓ Total de Tests: 22                                    |
|   ✓ Pasaron: 22 / 22 (100% SUCCESS)                       |
|   ✓ Análisis de Código: 0 Errores, 0 Warnings             |
|   ✓ Tiempo de Ejecución: 4.8 segundos                     |
+-----------------------------------------------------------+
```

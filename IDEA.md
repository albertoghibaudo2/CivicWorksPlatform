# CivicWorks Platform

CivicWorks es una plataforma de innovación cívica diseñada para transformar la gestión de obras públicas municipales en un proceso participativo, transparente y eficiente. Utilizando tecnologías modernas de backend y frontend, busca empoderar al ciudadano permitiéndole proponer mejoras urbanas, debatir presupuestos y auditar la ejecución final de las obras.

---

## 📖 Visión del Proyecto
CivicWorks es una plataforma de innovación cívica diseñada para transformar la gestión de obras públicas municipales en un proceso participativo, transparente y eficiente. Utilizando tecnologías modernas de backend y frontend, busca empoderar al ciudadano permitiéndole proponer mejoras urbanas, debatir presupuestos y auditar la ejecución final de las obras.

---

## 📊 Detalle de Datos de Entrada (Baseline Frontend)
Para facilitar el análisis funcional y la detección de datos faltantes, se detallan a continuación los campos requeridos actualmente por la interfaz de usuario:

### 1. Registro de Ciudadano
*   **Nombre Completo**: `fullName` (String)
*   **Email**: `email` (String)
*   **Contraseña**: `password` (String)
*   **Ubicación**:
    *   País: `country`
    *   Provincia: `province`
    *   Localidad: `locality` (Utilizada para Geofencing)
*   **Domicilio**: `address` (Calle y Altura)
*   **Identidad**: `dni` (String)

### 2. Registro de Empresa
*   **Nombre de la Empresa**: `fullName` (Reutiliza el campo de nombre)
*   **Email Corporativo**: `email`
*   **Contraseña**: `password`
*   **Ubicación Fiscal/Operativa**: `country`, `province`, `locality`
*   **Domicilio Fiscal**: `address`
*   **Identificación Tributaria**: `cuit` (String)

### 3. Creación de Propuesta de Obra (Ciudadano)
*   **Título**: `title` (Máx 100 caracteres)
*   **Alcance**: `scope` (Enum: LOCAL, PROVINCIAL, NATIONAL)
*   **Ubicación Precisa**:
    *   `latitude`, `longitude` (Capturados vía mapa)
    *   `country`, `province`, `locality` (Cascada dinámica)
*   **Descripción**: `description` (Máx 2000 caracteres)
*   **Etiquetas**: `tags` (List<String>)
*   > [!NOTE]
> El ciudadano no ingresa presupuesto. Los costos son determinados competitivamente por las empresas en la fase de licitación.

### 4. Presentación de Oferta/Bidding (Empresa)
*   **Monto Total**: `amount` (BigDecimal en backend)
*   **Descripción Técnica**: `description` (Soporte para Markdown/Texto)
*   **Desglose por Hitos**: Lista de objetos con:
    *   Nombre del Hito, Descripción, Monto ($) y Duración (días).
    *   URL de Adjunto (`attachmentUrl`): Planos, pliegos o facturas técnicas.

### 5. Validación de Hitos (neighbors)
*   **Evidencia**: `evidenceUrl` (Subida por la empresa al finalizar hito)
*   **Voto**: Positivo / Negativo.
*   **Quórum**: 10% de la población de la localidad.

---

## 🔄 Ciclo de Gestión por Hitos y Financiamiento Adaptativo
CivicWorks utiliza un modelo de ejecución iterativa para minimizar riesgos financieros y asegurar la calidad:

1.  **Licitación Ganadora**: Al aprobarse una propuesta (5% votos), el sistema selecciona el **primer hito** como objetivo actual.
2.  **Financiamiento Dinámico**: La plataforma solo solicita inicialmente el dinero necesario para cubrir el **hito activo**. Se sigue recaudando dinero para los hitos posteriores de forma paralela a la ejecución.
3.  **Finalización de Hito**: La empresa marca el hito como terminado subiendo fotos/evidencia y fijando la fecha de cierre.
4.  **Certificación Vecinal**: Los vecinos verifican la obra y votan en el chat vencial.
5.  **Pago y Progresión**: Si se alcanza el quórum de validación (10% de la población):
    *   Se liberan los fondos del hito a la empresa automáticamente.
    *   Se habilita el inicio del siguiente hito.
    *   El objetivo de financiamiento (Funding Goal) se actualiza al monto del nuevo hito activo.
6.  **Cierre de Proyecto**: Al validar el último hito, el proyecto se marca como `COMPLETED`.

---

## 🚀 Características Clave e Implementaciones

### 🌍 Para Ciudadanos (Auditoría Social)
- **Geolocalización de Propuestas**: Creación de necesidades urbanas (baches, iluminación, plazas) marcando el punto exacto en un mapa interactivo (OpenStreetMap).
- **Geofencing y Padrones**: Restricción de participación basada en la residencia del usuario. Solo los vecinos de la zona impactada pueden votar.
- **Censo 2022 Integration**: Lógica de aprobación basada en datos demográficos reales de la República Argentina. Los quórums de aprobación (5%) y certificación (10%) son dinámicos según la población de la localidad.
- **Validación de Ejecución**: Los ciudadanos actúan como inspectores finales de obra, votando la conformidad para que el sistema proceda al pago.

### 🏢 Para Empresas (Licitación Transparente)
- **Licitación por Hitos (Milestones)**: Envío de propuestas formales divididas en fases técnicas (Ej: 1. Nivelación, 2. Pavimentado, 3. Pintura).
- **Chat Multimedia de Gestión**: Comunicación directa con la comunidad adjuntando planos PDF, audios explicativos y fotos del progreso.
- **Pago Condicional**: Seguridad financiera mediante la simulación de Smart Contracts: "Sin validación ciudadana, no hay liberación de fondos".

### 💬 Inteligencia Social
- **Channels Segmentados**: Chat dividido en "VECINAL" (local) y "PÚBLICO" (global) para debates diferenciados.
- **Búsqueda Geoespacial**: Filtros rápidos para encontrar proyectos cercanos o por palabras clave.

---

## 🛠️ Arquitectura Técnica

El sistema utiliza una arquitectura robusta y escalable:

- **Backend**: Java 17 + Spring Boot 3.x
  - **API Gateway**: Spring Cloud Gateway para enrutamiento y seguridad centralizada.
  - **Auth**: JWT (JSON Web Tokens) para sesiones seguras.
  - **Persistencia**: MySQL (Datos transaccionales) + Redis (Caché de Feed y Chat).
  - **Mensajería**: Kafka para el procesamiento de eventos de notificación.
  - **Búsqueda**: Elasticsearch para indexación geoespacial de proyectos.
- **Frontend**: Flutter 3.x
  - **Mapping**: `flutter_map` + OSM.
  - **State**: Provider.
- **Data Ingestion**: Python 3.x para el procesamiento masivo de datos del Censo Nacional 2022.

---

## 🧪 Casos de Uso (User Journeys)

### 1. El Ciclo de una Mejora Urbana
1.  **Detección**: Juan nota un bache peligroso en su calle y lo reporta en la app con una foto y coordenadas exactas.
2.  **Consenso**: Otros 50 vecinos apoyan la propuesta.
3.  **Bidding**: Dos constructoras envían sus propuestas económicas y planes de obra. Juan y sus vecinos eligen la más conveniente.
4.  **Ejecución**: La empresa inicia la obra. El estado cambia a *IN_PROGRESS*. Juan puede ver fotos del avance en el chat.
5.  **Certificación**: La empresa termina y solicita la validación. Juan recibe una notificación, inspecciona el bache arreglado y vota "CONFORME".
6.  **Cierre**: Se alcanza el quórum necesario (10% de la población local), el pago se autoriza y el proyecto se marca como *COMPLETED*.

### 2. Gestión Corporativa y Búsqueda de Talento
- Las empresas pueden registrar personal técnico buscando por email en la base de datos de usuarios calificados, creando equipos multidisciplinarios para las licitaciones.

---

## ⚙️ Instalación y Configuración

### Requisitos
- **Java JDK 17**
- **Flutter SDK**
- **Docker & Docker Compose**
- **Python 3.x**

### Pasos de Despliegue
1.  **Infraestructura**:
    ```bash
    docker-compose up -d  # Inicia MySQL (p. 3307), Redis, Kafka y Elasticsearch
    ```
2.  **Carga de Datos Demográficos**:
    ```bash
    cd scripts
    python load_census.py census_2022_municipalities.csv
    ```
3.  **Backend**:
    ```bash
    cd backend
    mvn spring-boot:run
    ```
4.  **App**:
    ```bash
    cd frontend
    flutter run
    ```

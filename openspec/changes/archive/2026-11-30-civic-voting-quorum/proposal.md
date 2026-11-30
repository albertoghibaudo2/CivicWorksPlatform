# Proposal: Civic Voting, Census Quorum and Resilient Demographics

## Why
Citizens accessing the CivicWorks Platform need an intuitive, friction-free way to endorse public work proposals, participate in contractor bidding selection, and fulfill Argentine civic quorum thresholds established by the INDEC 2022 Census. Previously, the project debate screen lacked voting controls for citizens, and offline or delayed network states could prevent demographic dropdowns from loading.

## What Changes
- **Citizen Sponsorship Voting**: Exposed a free, interactive voting action (`VOTAR Y APOYAR ESTA OBRA`) in the project discussion header when a project is in `PROPOSED` status.
- **Contractor Proposal Voting**: Added a modal dialog allowing citizens to review competing contractor proposals and vote for their preferred budget bid (`VER OFERTAS DE EMPRESAS Y VOTAR LICITACION`).
- **Resilient Demographics & Fallback**: Ensured that `CreateProjectScreen` preloads all 24 Argentine provinces and default localities from `LocationData` immediately, seamlessly augmenting them with backend INDEC Census 2022 population figures once loaded.
- **Demographic Quorum Calculation**: Calibrated civic quorums dynamically based on locality population tiers (from 5-100 votes in small towns to 250-1,500 votes in large metropolitan areas).
- **Fiscal Identity Validation**: Validated Argentine DNI (7-8 digits) and AFIP CUIT (11 digits with Módulo 11 algorithm).

## Capabilities

### New Capabilities
- `civic-voting`: Covers citizen voting rights, project sponsorship endorsement, demographic quorum fulfillment, and contractor tender voting.
- `demographics-identity`: Covers Argentine INDEC 2022 census demographic mapping, DNI/CUIT fiscal verification, and resilient offline dropdown loading.

### Modified Capabilities
<!-- None currently modified; these are foundational baseline capabilities -->

## Impact
- **Backend Endpoints**:
  - `POST /api/works/{id}/sponsor`: Records citizen endorsement vote free of charge.
  - `GET /api/works/{id}/proposals`: Retrieves all contractor budget proposals for a project.
  - `POST /api/works/vote-proposal`: Allows citizens to cast a vote for a specific contractor proposal.
  - `GET /api/works/demographics/provinces` & `/localities`: Exposes INDEC 2022 demographic datasets.
- **Frontend Screens**:
  - `frontend/lib/screens/project_discussion_screen.dart`: Visual quorum progress bar and interactive voting buttons.
  - `frontend/lib/screens/create_project_screen.dart`: Pre-populated resilient dropdowns with instant province/locality choices.
  - `frontend/lib/services/api_service.dart`: Added `getProposalsByProject` and updated auth and voting services.

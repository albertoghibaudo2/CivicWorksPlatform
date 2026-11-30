# CivicWorks Platform Constitution

## Core Principles

### I. Spec-Driven Intent (NON-NEGOTIABLE)
Every feature, enhancement, and architectural change must begin with a formal specification (`openspec/` or `.specify/`) before implementation. Coding without an explicit intent specification or approved change proposal is strictly prohibited. The specification is the single source of truth for requirements, scope, scenarios, and acceptance criteria.

### II. Zero-Cost Citizen Participation & INDEC Quorum
Citizen participation (voting, project sponsorship, and milestone validation) is a constitutional civic right and must remain 100% free of charge. Voting must never be gated behind payment gateways, fees, or wallet balances. Voting quorums are strictly scaled according to the official INDEC 2022 Census data across Argentina's 2,291 localities (from 5-100 votes in small pueblos to 250-1,500 votes in major metropolitan areas).

### III. Strict Quality & Testing Gates
No code reaches production without passing all quality gates:
1. **Backend Tests:** 100% passing test suite via `mvn test` (minimum 60/60 unit and integration tests passing).
2. **Frontend Tests:** 100% passing test suite via `flutter test` (minimum 24/24 widget and unit tests passing).
3. **Static Analysis:** `flutter analyze` must report 0 errors and 0 warnings.
4. **Encoding Integrity:** All source files (`.java`, `.dart`, `.md`, `.json`, `.yml`) must strictly use UTF-8 encoding without Byte Order Mark (BOM).

### IV. Demographic & Fiscal Integrity
All citizen and company identification must adhere to official Argentine legal standards:
1. **DNI Validation:** 7-8 numeric digits for Argentine citizens.
2. **CUIT Validation:** 11 numeric digits validated via official AFIP Módulo 11 checksum algorithm.
3. **Public Works Transparency:** Financial amounts are denominated in Argentine Pesos (`$ ARS`) and subject to statutory price redetermination indices (CAC/INDEC) under Argentine Public Works Law (Ley 13.064).

### V. Gateway Architecture & Resilient UI
All frontend communications route through Spring Cloud API Gateway (`:8085`) to Backend (`:8081`). Frontend screens must implement offline fallback data (such as `LocationData`) to prevent UI freezes or empty dropdowns during initial network handshakes.

## Technical Governance

### Multi-Platform & Windows Compatibility
Development commands must run safely on Windows PowerShell and bash environments. Shell operations must avoid shell-specific chaining syntax (`&&`) in PowerShell and verify that line endings and encodings remain standard across environments.

### Audit Trail & Verification
All changes must maintain traceability between user stories (`UserStory/`), specs (`openspec/specs/`), implementation tasks, and changelogs (`History/`).

### Git Safety
Automated commits are strictly forbidden without explicit human user authorization. Working trees must remain clean and verifiable.

**Version**: 1.0.0 | **Ratified**: 2026-11-30 | **Last Amended**: 2026-11-30

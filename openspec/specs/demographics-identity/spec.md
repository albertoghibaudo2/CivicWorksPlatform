# demographics-identity Specification

## Purpose

Provides verified Argentine demographic datasets across 2,291 localities with resilient offline UI dropdown fallbacks and official DNI and CUIT fiscal identity verification.

## Requirements

### Requirement: Resilient Geographic Dropdown Preloading
The system SHALL instantly populate Argentine provinces and default locality choices upon screen initialization to prevent empty UI dropdown states.

#### Scenario: User opens new project proposal screen
- **WHEN** a user navigates to the "Nueva Propuesta" screen
- **THEN** all 24 Argentine jurisdictions are immediately selectable in the province dropdown without waiting for network responses

#### Scenario: Backend census enrichment
- **WHEN** the backend demographics service responds with official INDEC 2022 data
- **THEN** the system enriches the locality list with official municipality populations

### Requirement: Argentine Fiscal and Identity Validation
The system SHALL validate citizen DNI and enterprise CUIT numbers against official Argentine format and checksum rules.

#### Scenario: Citizen registers with valid DNI
- **WHEN** a citizen submits a 7 or 8-digit numeric DNI
- **THEN** the system validates the format and registers the identity

#### Scenario: Company registers with CUIT
- **WHEN** an enterprise submits an 11-digit CUIT
- **THEN** the system verifies the AFIP Módulo 11 checksum and accepts valid tax identifiers

# Design: Civic Voting, Census Quorum and Resilient Demographics

## Context
See `proposal.md` for background and civic motivation. The platform runs a Spring Boot backend (:8081) fronted by Spring Cloud Gateway (:8085), with a Flutter Web client. Citizen interactions must be 100% free and responsive, even when initial backend data queries take time to resolve.

## Goals / Non-Goals

**Goals:**
- Provide direct citizen voting endpoints and UI actions in `ProjectDiscussionScreen`.
- Support dual voting modes: project endorsement quorum (`SPONSORSHIP`) and competitive contractor proposal adjudication (`BUDGET_SELECTION`).
- Ensure UI dropdown resilience in `CreateProjectScreen` through static fallback data (`LocationData`) synchronized with backend demographics.
- Enforce strict Argentine fiscal validations (DNI and AFIP CUIT Módulo 11) at registration and backend controllers.

**Non-Goals:**
- Payment gateway integration for voting (strictly prohibited by Constitution).
- Real-time WebSocket broadcasting of vote counters (HTTP polling and provider refresh is sufficient).

## Decisions

### Decision 1: Free Sponsorship Voting via Spring Boot & VoteType.SPONSORSHIP
- **Approach**: Leverage existing `Vote` entity with `VoteType.SPONSORSHIP` and `PublicWorkService.sponsorProject`.
- **Rationale**: Reuses database schema and atomic transaction guarantees while keeping votes 100% cost-free.
- **Alternative considered**: Implementing a dedicated sponsorship entity. Rejected due to unnecessary schema duplication.

### Decision 2: Multi-tier Census Quorum Model
- **Approach**: Calculate `targetVotes` dynamically based on population tiers (pueblos: 5-100; medianos: 15-300; intermedios: 50-500; metrópolis: 250-1,500).
- **Rationale**: A flat 5% census quorum required >90,000 votes in La Matanza or >150,000 in CABA, which is unattainable for municipal neighborhood works.
- **Alternative considered**: Flat percentage with minimum floor. Rejected because linear percentages still explode in large cities.

### Decision 3: Resilient Two-Phase Demographic Dropdown Loading
- **Approach**: In Flutter `CreateProjectScreen`, initialize `_provinces = LocationData.argentinaProvinces` and populate localities immediately from local map on province selection, then fetch backend `/demographics/localities` in the background to augment with INDEC population data.
- **Rationale**: Eliminates empty or disabled dropdown bugs caused by network latency or backend startup order.
- **Alternative considered**: Blocking loader with full-screen spinner. Rejected because it degrades user onboarding experience if the network has latency.

## Risks / Trade-offs

- **[Risk: Stale local demographic fallback]** → *Mitigation*: Fallback includes canonical names of 24 jurisdictions and main municipalities; backend always enriches with exact INDEC 2022 census codes and populations when connected.
- **[Risk: Double voting]** → *Mitigation*: Unique composite constraint / repository query `findByUserIdAndProjectIdAndType` guarantees single vote per citizen per project.

## Migration Plan
1. Flyway migration maintains backwards compatibility; no database drops required.
2. Spring Boot backend deployed to :8081, Gateway to :8085.
3. Flutter Web client compiled and served cleanly.

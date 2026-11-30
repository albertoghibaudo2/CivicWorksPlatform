# civic-voting Specification

## Purpose

Enables citizens to endorse public works proposals, meet demographic census quorum thresholds, and participate in contractor bidding selection without financial cost.

## Requirements

### Requirement: Free Citizen Project Sponsorship
The system SHALL allow verified citizen users to register their endorsement vote for any public work in PROPOSED status free of charge.

#### Scenario: Citizen votes to endorse a proposed work
- **WHEN** an authenticated citizen presses "VOTAR Y APOYAR ESTA OBRA" on a project in PROPOSED status
- **THEN** the system increments the project sponsor count by 1 and confirms the vote without requesting payment

#### Scenario: Duplicate endorsement vote prevented
- **WHEN** a citizen who has already voted for a project attempts to vote again on the same project
- **THEN** the system rejects the request with an explanatory message stating they have already endorsed this project

### Requirement: Scaled Census Quorum Display
The system SHALL display the current endorsement count against the required demographic census quorum calculated for the project's locality.

#### Scenario: Project quorum progress rendering
- **WHEN** a citizen views a project in PROPOSED status
- **THEN** the header displays the current vote count and required quorum signatures based on the INDEC 2022 population tier

### Requirement: Contractor Bid Voting
The system SHALL allow citizens to review all technical contractor budget proposals and cast an adjudication vote.

#### Scenario: Citizen votes for a contractor budget proposal
- **WHEN** an authenticated citizen selects a contractor proposal and confirms "VOTAR ESTA OFERTA"
- **THEN** the system registers the vote, updates the proposal vote count, and refreshes the discussion view

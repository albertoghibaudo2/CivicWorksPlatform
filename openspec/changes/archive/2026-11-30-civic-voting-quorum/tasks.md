# Tasks

## 1. Backend Civic Voting & Demographic Endpoints

- [x] 1.1 Implement `findByProjectId` in `BudgetProposalRepository` and verify with `mvn test-compile`
- [x] 1.2 Implement `getProposalsByProjectId` in `PublicWorkService` and verify unit test passes
- [x] 1.3 Add `GET /{projectId}/proposals` endpoint in `WorkController` and verify route handles requests
- [x] 1.4 Validate free sponsorship voting in `PublicWorkService.sponsorProject` and verify `PublicWorkServiceTest` passes with `mvn test`

## 2. Frontend Citizen Voting & Quorum Interface

- [x] 2.1 Add `getProposalsByProject` to `ApiService` in Flutter frontend
- [x] 2.2 Implement citizen endorsement action `VOTAR Y APOYAR ESTA OBRA` in `ProjectDiscussionScreen`
- [x] 2.3 Implement contractor proposal review and adjudication modal `VER OFERTAS DE EMPRESAS Y VOTAR LICITACION` in `ProjectDiscussionScreen`
- [x] 2.4 Verify null-safe handling of proposal fields (`companyName`, `description`) in `ProjectDiscussionScreen`

## 3. Resilient Demographics & Dropdown Fallbacks

- [x] 3.1 Preload 24 Argentine jurisdictions from `LocationData.argentinaProvinces` in `CreateProjectScreen`
- [x] 3.2 Implement resilient fallback for municipal localities in `CreateProjectScreen._onProvinceChanged`
- [x] 3.3 Verify dropdowns render immediately and without errors on screen load

## 4. Verification & Quality Gates

- [x] 4.1 Run full backend test suite with `cd backend; mvn test` and verify 60/60 tests pass
- [x] 4.2 Run full frontend widget test suite with `cd frontend; flutter test` and verify 24/24 tests pass
- [x] 4.3 Run static analysis with `cd frontend; flutter analyze` and verify 0 errors and 0 warnings
- [x] 4.4 Verify UTF-8 encoding without BOM on all modified source files

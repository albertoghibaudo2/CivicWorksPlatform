# CivicWorks Platform — API Contract

> **Source of truth:** Spring Boot backend (`backend/`, Spring Security + springdoc-openapi `2.2.0`).
> **Live OpenAPI spec:** `GET /v3/api-docs` · UI: `GET /swagger-ui.html` (server default port `8085`).
> **Frontend:** Flutter/Dart client `frontend/lib/services/api_service.dart`.
>
> ⚠️ **Note on the original task wording:** the issue text references "NestJS", but the
> actual backend is a **Java 21 / Spring Boot 3.1.5** service (`com.civicworks`). This
> contract documents the real backend. The deliverables (OpenAPI completeness + typed
> Flutter client) apply unchanged.

---

## 1. Base URL

| Environment | Base URL |
| ----------- | -------- |
| Local (Android emulator) | `http://10.0.2.2:8085` |
| Local (Web / `kIsWeb`)    | `http://localhost:8085` |

All paths below are **relative to `/api`** (e.g. `POST /api/auth/login`).

---

## 2. Authentication model

The backend uses **JWT Bearer** tokens (`io.jsonwebtoken` / jjwt `0.11.5`).

- Tokens are issued by `POST /api/auth/login` (returns `AuthResponse.token`).
- Clients must send `Authorization: Bearer <token>` on protected requests.
- The token is opaque to clients; expiry/validation is server-side.

### 2.1 Effective authorization matrix (from `SecurityConfig`)

`SecurityConfig.filterChain` currently permits the following path patterns to **everyone**
(`permitAll()`); everything else requires an authenticated principal:

| Pattern | Scope | Requires auth? |
| ------- | ----- | -------------- |
| `/api/auth/**` | Auth, registration, password recovery | ❌ Public |
| `/api/works/**` | Projects, proposals, votes, posts, milestones | ❌ Public |
| `/api/uploads/**` | File upload / download | ❌ Public |
| `/api/profile/**` | Profiles, walls, employment, skills | ❌ Public |
| `/api/payments/**` | MercadoPago preferences, webhooks, mock verify | ✅ **Authenticated** |
| (everything else) | — | ✅ Authenticated |

> 🔒 **Security finding (out of scope to fix here):** `/api/works/**`, `/api/profile/**`
> and `/api/uploads/**` are `permitAll()`, including **state-changing** operations such as
> `DELETE /api/works/posts/{postId}`, `POST /api/works/{id}/finish`,
> `POST /api/auth/{id}/force-verify`, and `PUT /api/profile/{userId}/edit`. The OpenAPI
> contract below documents the **current** behavior; tightening these to require auth is a
> separate security task.

### 2.2 OpenAPI security scheme

`SwaggerConfig` now declares a `bearerAuth` (HTTP/bearer/JWT) scheme and applies it globally;
the public controllers above are annotated `@SecurityRequirements(value = {})` so the
generated spec reflects the matrix in §2.1 accurately.

---

## 3. Endpoint inventory

Legend: 🔓 = public, 🔒 = requires JWT.

### 3.1 Auth — `AuthController` (`/api/auth`) 🔓

| Method & Path | Request | Response | Notes |
| --- | --- | --- | --- |
| `POST /api/auth/register` | `RegisterRequest` (JSON) | `AuthResponse` | Role must be `CITIZEN` or `COMPANY`. |
| `POST /api/auth/login` | `LoginRequest` `{email, password}` | `AuthResponse` | Issues JWT. |
| `POST /api/auth/verify-email` | query `token` | `String` | Email verification. |
| `POST /api/auth/{id}/force-verify` | path `id` | `String` | Admin-style override (public ⚠️). |
| `POST /api/auth/forgot-password` | query `email` | `String` | |
| `POST /api/auth/reset-password` | query `token`, body `String newPassword` | `String` | Raw `String` body (see §5 gaps). |
| `POST /api/auth/{userId}/password/change` | path `userId`, query `oldPassword`,`newPassword` | `String` | |
| `GET /api/auth/security-question` | query `email` | `String` | |
| `POST /api/auth/password/recover-question` | query `email`,`answer`,`newPassword` | `String` | |
| `POST /api/auth/{id}/team` | path `id`, query `email` | `String` | Adds team member. |
| `GET /api/auth/search` | query `query` | `List<User>` | |
| `GET /api/auth/{id}/team-details` | path `id` | `List<User>` | |

`LoginRequest`: `{ email: string, password: string }` (both `@NotBlank`, email formatted).
`RegisterRequest` fields: `email`, `password` (min 6), `fullName`, `country`, `province`,
`locality`, `address`, `role` (`CITIZEN|COMPANY`), optional `dni`, `cuit`.
`AuthResponse`: `{ token: string, user: User }`.

### 3.2 Works — `WorkController` (`/api/works`) 🔓

| Method & Path | Request | Response | Notes |
| --- | --- | --- | --- |
| `POST /api/works/propose` | `ProjectDTO` | `ProjectDTO` | |
| `GET /api/works` | — | `List<ProjectDTO>` | |
| `GET /api/works/{id}/context` | path `id` | `Map{population:long, targetVotes:long}` | |
| `GET /api/works/my-proposals` | query `userId` | `List<ProjectDTO>` | |
| `POST /api/works/vote-proposal` | query `userId`,`proposalId` | `String` | |
| `GET /api/works/demographics/provinces` | — | `List<String>` | |
| `GET /api/works/demographics/localities` | query `province` | `List<Map>` | each `{cityName, population}` |
| `POST /api/works/{id}/sponsor` | path `id`, query `userId` | `String` | |
| `POST /api/works/{id}/close-vote` | path `id`, query `userId` | `String` | |
| `DELETE /api/works/posts/{postId}` | path `postId`, query `userId` | `void` | |
| `GET /api/works/proposal/{id}` | path `id` | `BudgetProposal` | |
| `POST /api/works/submit-proposal` | `BudgetProposal` | `BudgetProposal` | |
| `PUT /api/works/proposal/{id}` | path `id`, query `userId`, body `BudgetProposal` | `BudgetProposal` | |
| `DELETE /api/works/proposal/{id}` | path `id`, query `userId` | `void` | |
| `POST /api/works/{id}/finish` | path `id`, query `companyId` | `String` | |
| `POST /api/works/{id}/validate` | path `id`, query `userId`,`positive:bool` | `String` | |
| `POST /api/works/{projectId}/posts` | `SocialPost` | `SocialPost` | |
| `POST /api/works/milestones/{milestoneId}/mark-complete` | query `companyId`,`evidenceUrl` | `String` | |
| `POST /api/works/milestones/{milestoneId}/validate` | query `userId`,`positive:bool` | `String` | |
| `GET /api/works/{projectId}/posts` | path `projectId`, query `channel` | `List<SocialPost>` | |
| `GET /api/works/search` | query `query` | `List<PublicWorkProject>` | |
| `GET /api/works/geo-search` | query `lat`,`lon`,`radius` | `List<PublicWorkProject>` | |
| `GET /api/works/{projectId}/posts/search` | path `projectId`, query `query` | `List<SocialPost>` | |
| `POST /api/works/change-request` | `ProjectChangeRequest`, query `userId` | `ProjectChangeRequest` | |
| `POST /api/works/change-request/{requestId}/vote` | path `requestId`, query `userId`,`positive:bool` | `String` | |

### 3.3 Milestones — `MilestoneController` (`/api/works/{projectId}/milestones`) 🔓

| Method & Path | Request | Response |
| --- | --- | --- |
| `GET /api/works/{projectId}/milestones` | — | `List<Milestone>` |
| `POST /api/works/{projectId}/milestones` | `Milestone` | `Milestone` |
| `POST /api/works/{projectId}/milestones/{milestoneId}/complete` | path `projectId`,`milestoneId` | `Milestone` |

### 3.4 Profile — `ProfileController` (`/api/profile`) 🔓

| Method & Path | Request | Response |
| --- | --- | --- |
| `GET /api/profile/{userId}` | path `userId` | `User` |
| `PUT /api/profile/{userId}/edit` | path `userId`, body `User` | `User` |
| `GET /api/profile/{userId}/wall` | path `userId` | `List<SocialPost>` |
| `POST /api/profile/{userId}/wall/post` | path `userId`, body `SocialPost` | `SocialPost` |
| `POST /api/profile/employment/request` | query `employeeId`,`employerId`,`role` | `Employment` |
| `PUT /api/profile/employment/{id}/validate` | path `id`, query `employerId` | `Employment` |
| `POST /api/profile/{userId}/skills` | path `userId`, query `skillName`,`category` | `List<Skill>` |

### 3.5 Uploads — `FileController` (`/api/uploads`) 🔓

| Method & Path | Request | Response |
| --- | --- | --- |
| `POST /api/uploads` | `multipart/form-data` file (`file`) | `String` (relative URL `/api/uploads/files/{filename}`) |
| `GET /api/uploads/files/{filename}` | path `filename` | `Resource` (file stream) |

### 3.6 Payments — `PaymentController` (`/api/payments`) 🔒

| Method & Path | Request | Response | Notes |
| --- | --- | --- | --- |
| `POST /api/payments/create-preference` | `Map<String,Object>` `{projectId, userId, amount, type}` | `String` (MercadoPago init point URL) | Untyped body (see §5). |
| `POST /api/payments/verify-mock` | `Map<String,String>` `{preferenceId}` | `String` | Dev-only mock. |
| `POST /api/payments/webhook` | `Map<String,Object>` (MercadoPago payload) | `void` | Untyped body. |

---

## 4. Key schemas

### `User` (`model.mysql.User`)
`id, email, password, fullName, country, province, locality, address, floor, postalCode,
phoneNumber, profileImageUrl, bio, websiteOrSocialLink, securityQuestion, securityAnswer,
role (CITIZEN|COMPANY), walletBalance, teamMemberIds:Long[], dni, cuit, birthDate,
profession, foundationDate, industry, taxCategory, employeeCount, skills:Skill[],
createdAt, updatedAt, isEmailVerified, verificationToken`.

### `ProjectDTO` (`dto.ProjectDTO`)
`id, title, description, latitude, longitude, scope, country, zone, budgetRequired,
budgetCollected, approvalVotes, executorCompanyId, winningProposalId,
validationPositiveVotes, validationNegativeVotes, proposerId, status, sponsorsCount,
createdAt, tags:String[], targetPopulation, targetVotes`.

### Other response entities
`BudgetProposal`, `ProjectChangeRequest`, `Milestone`, `SocialPost`, `Employment`, `Skill`,
`PublicWorkProject` — JPA entities serialized directly. Enumerations used:
`User.UserRole {CITIZEN, COMPANY}`, `PublicWorkProject.ProjectStatus`,
`PublicWorkProject.ProjectScope`.

---

## 5. OpenAPI completeness — gaps & recommendations

**What is now documented (this pass):**
- ✅ `SwaggerConfig` declares a `bearerAuth` JWT scheme; protected endpoints (`/api/payments/**`)
  carry the requirement; public controllers are explicitly marked public.
- ✅ This contract doc captures every route, its auth status, request shape, and response type.

**Remaining gaps (recommended follow-ups):**
1. **Untyped request bodies.** `POST /api/payments/*` and `POST /api/auth/reset-password`
   accept raw `Map` / `String`. Replace with dedicated DTOs (`PaymentRequest`,
   `ResetPasswordRequest`) so the generated client has typed inputs.
2. **Untyped responses.** Several endpoints return `ResponseEntity<?>` / `String` / raw
   `Map` (e.g. `getProjectContext`, `vote-proposal`, `demographics/localities`). Introduce
   result DTOs for precise schemas.
3. **No `@Operation`/`@ApiResponse` metadata.** Controllers lack OpenAPI annotations, so the
   generated UI has no summaries or documented error codes. Add `@Operation(summary=...)` and
   `@ApiResponse` per endpoint.
4. **Authorization hardening (security).** The `permitAll()` surface for mutating endpoints
   (see §2.1) should be reviewed — this is a security task, not a docs task.
5. **Typed Flutter client.** Now that `/v3/api-docs` is auth-complete, generate a Dart client:

   ```bash
   openapi-generator-cli generate \
     -i http://localhost:8085/v3/api-docs \
     -g dart-dio \
     -o frontend/lib/generated_api \
     --additional-properties=pubName=civicworks_api
   ```
   Then migrate `services/api_service.dart` call sites to the generated client. (Optional
   per the original issue; the spec is now ready to support it.)

---

## 6. How to view the live spec

```bash
# From the backend working directory
./mvnw -q spring-boot:run      # or: mvn spring-boot:run
# then open:
#   http://localhost:8085/swagger-ui.html
#   http://localhost:8085/v3/api-docs
```

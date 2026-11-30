# CivicWorks Platform - Technical Architecture (Accessibility Edition)

## 🏗️ High-Level Architecture Diagram

```
┌─────────────────────────────────────────────────────────────────────┐
│                         FLUTTER MOBILE APP                            │
├─────────────────────────────────────────────────────────────────────┤
│                                                                       │
│  ┌──────────────────────────────────────────────────────────────┐   │
│  │                    LAYER: DATA COLLECTION                      │   │
│  ├──────────────────────────────────────────────────────────────┤   │
│  │  • AccessibleForms                                           │   │
│  │    - Progressive disclosure forms                             │   │
│  │    - Character-by-character DNI validation                    │   │
│  │    - Visual character grouping (00.000.000 format)           │   │
│  │                                                                │   │
│  │  • Address Autocomplete                                       │   │
│  │    - Argentine geocoding integration                          │   │
│  │    - Province/cascading locality dropdown                      │   │
│  └──────────────────────────────────────────────────────────────┘   │
│                             ↓                                        │
│  ┌──────────────────────────────────────────────────────────────┐   │
│  │                LAYER: NAVIGATION & ACCESS                      │   │
│  ├──────────────────────────────────────────────────────────────┤   │
│  │  • BottomNavEnhanced                                          │   │ 
│  │    - Direct chat route priority                               │   │
│  │    - Min 48dp touch targets                                   │   │
│  │                                                                │   │
│  │  • ChatQuickAccess      ← Fixed floating button (WCAG)       │   │
│  │                         WCAG contrast: 7:1+                   │   │
│  │    - Project chat direct links                                 │   │
│  │    - Unread count visual indicators                           │   │
│  └──────────────────────────────────────────────────────────────┘   │
│                             ↓                                        │
│  ┌──────────────────────────────────────────────────────────────┐   │
│  │                LAYER: INTERACTIVE WALKTHROUGH                  │   │
│  ├──────────────────────────────────────────────────────────────┤   │
│  │  • OnboardingWizard                                            │   │
│  │    - Screenshot-based steps                                    │   │
│  │    - Spanish/English toggle                                    │   │
│  │    - Skip with haptic feedback (accessibility)                 │   │
│  │                                                                │   │
│  │  • GestureAccessibility                                        │   │
│  │    - Pinch-to-zoom overlays                                    │   │
│  │    - Haptic confirmations                                      │   │
│  └──────────────────────────────────────────────────────────────┘   │
│                             ↓                                        │
│  ┌──────────────────────────────────────────────────────────────┐   │
│  │                    LAYER: VISUAL DESIGN                        │   │
│  ├──────────────────────────────────────────────────────────────┤   │
│  │  • WCAG-AA-Colors                                             │   │
│  │    - Primary: #1E3A8A (contrast ratio: 9.2:1)                  │   │
│  │    - Secondary: #475569 (contrast ratio: 6.4:1 on light bg)   │   │
│  │                                                                │   │
│  │  • SemanticTypography                                   Lato   │   │
│  │    h1: 32px, h2: 24px, body: 16px, caption: 12px            │   │
│  │    Line-height for each element (1.5-2.0)                     │   │
│  └──────────────────────────────────────────────────────────────┘   │
│                                                                       │
└─────────────────────────────────────────────────────────────────────┘
          ↓ API GATEWAY | Spring Cloud Gateway | JWT Auth
┌──────────────────────────────┬───────────────────────────────────┐
│       BACKEND SERVICES        │    EXTERNAL INTEGRATIONS          │
├──────────────────────────────┼───────────────────────────────────┤
│  • Proposal Management        │  • Geocoding API (OpenStreetMap)   │
│  • Milestone Tracking         │  • Census 2022 API                 │
│  • Chat/Notifications Server  │  • Geolocation Service              │
│  • Validation Engine          │  • Payment Gateway                  │
└──────────────────────────────┴───────────────────────────────────┘
                         ↓↓ MySQL + Redis ↓↓
```

## 📊 State Diagram - Proposal Lifecycle with Accessibility Events

```
┌──────────┐     Create New Proposal     ┌─────────────────┐
│ UNDEFINED │ ─────────────────────→     │ DRAFT            │
│           │                            │                   │  
└──────────┘                             ▼                   │
         ┌──────────────────────────────►│ NEEDS COORDINATION  │  ◄──────────────────────────┐
         │                               │                   │                          │      │
         │                              ┌─►│ SUBMITTED        │───Validate: ✓→┌────────────┼────┤
         │                    Citizen   │                                       │      Chat Access    │    │
         │              Approval (5%):   │ ───────────────────────│ VALIDATED       │──┘      │
         │                               │                   ✕        ▼            │      │
         │                  Submit: ✓    │                   ┌─────►│ 1. Hito Active  │      │  Citizen Approval
         │  Show Walkthrough            │                   ┌────────     │ (Milestone   │      │  Required!
         │                              │                   └─◄┤           )             │      │  → Shows in chat
         │                    Validate   │                   └──────►│ 2. Empresa paga    │      │  via direct link
         │                  Evidence ✓   │                            │ (funds request)   │      │
         │                              │                            └─────────────┐     │        │
         │                       Chat    │                                      ▼     │      │
         │                      Access   │                         Citizen Vote: ✓→◄───────►│      │
         │                             ◄──│                    Citizen Vote: ✕    │      │      │      │
         │                              ┌─▼──────────────────────────────────┐     │      │      │
         │                               │  WAITING FOR QUÓRUM (10%)        │     │      │      │
         │                            ◄─────────────────────┬───────────►          │      │      │
         │                             Citizen Vote: ✓    ──│─────────────→              │      │      │
         │                              ┌──────────────────┤                      ▼      │      │      │
         │                               │ VALIDATED        ┌───────────────────────►CHAT ROOM       │
         │                    Pay Out: ◄────────────────────┤  (Release Funds to Company)   │      │      │
         │                            Quórum Reached: ✓    └───────────────┐            │      │      │
         │                              ┌──────────────────┼─────────────────►          │      │      │
         │                               │                 │                          │      │      │
         │                     Project COMPLETED  ◄───────┘                        ▼      │      │      │
         │                                        ┌───────────────────────────────┘      │      │      │
         │                                      Citizen Audit Confirmation               │      │      │
         │◄──────────────────────────────────────────────────────────────────────────────│      │      │
         │                           End of Proposal Lifecycle                            │      │      │
         └───────────────────────────────────────────────────────────────────────────────┘      │      │
                                                                                               │      │
                                                                                                ▼
                                                                                          PROJECT CLOSED

Legend:
✓ = Accessibility Check Passed (All WCAG AA tests met)
✕ = Accessibility Issue Detected → Show Walkthrough Reminder
Chat Access Required - Button shown with visual indicator
```

## 🔄 Component Architecture

### Message Sequence Diagram: Onboarding Flow

```
┌─────────────┐     ┌─────────────┐     ┌─────────────┐     ┌─────────────┐
│  Citizen    │     │   System    │     │   Backend    │     │    Chat      │
│  (App)      │◄────│  Frontend   │────►│  Service     │────►│   Server     │
└─────────────┘     └─────────────┘     └─────────────┘     └─────────────┘
         │              │                  │                  │
         │   1. Login   │                  │                  │
         │─────────────►│                  │                  │
         │              │                  │                  │
         │              │ Load user profile│                  │
         │              │──────────────────┼                  │
         │              │                  │──────────────────┼
         │              │                  │     403 No chat   │
         │              │                  │◄─────────────────┤
         │              │   Show login     │                  │
         │              │──────────────────┼                  │
         │              │   Success! Check│                  │
         │              │   auth token     │                  │
         │              │──────────────────┼                  │
         │              │                  │◄─────┐           │
         │              │   Get chat rooms │       │ Chat not  │
         │              │──────────────────┤    2xx│ configured └──►
         │              │                  │         ◄───────────┘
         │  2. Show     │                  │                  │
         │     Walkthrough │                  │             (Create chat room)
         │◄───────────────┼─────────────────┤                  │
         │                │ Display steps   │                  │
         │                │─────────────────┴─────────────────┤
         │  3. User      │                  │                  │
         │     completes │                  │                  │
         │     walkthrough│                  │                  │
         │───────────────►│                  │                  │
         │                │ Save preference  │                  │
         │                │──────────────────┤                  │
         │                 │                  │◄────────────────┼
         │                │                  │              Create proposal form
         │                │                  │              with auto-show walk-
         │  4. User ready│                  │              through on first sub-
         │     to submit │◄──────┬───────────▼──────────────────┤              mission
         │     proposal   │    │                               │  
         │───────────────►│    │                              │  
         │                │    │                            Upload evidence
         │       Submit  │    │                          (Progressive disclosure)
         │      proposal  │    ├────────────────────────────────┼────────────────►
         │───────────────►│    │                  │             │                
         │                │    │                  │◄────────────┤                
         │                │    │                    Process     └──────────────►
         │         Validate│   │                  |              (Milestone validation)
         │         DNI/Address│      Validate address            │                  
         │                 ◄─────────────────────────────────────┤                  
         │  Show real-time validation                          Error: Address not       
         │  feedback (live autocomplete error indicators)        found in database            
         │                                                  
         │                ┌───────────────────────────────────┐                   
         │                │   Chat Quick Access Button          │
         │                │   ◄──◄──◄──◄ Fixed WCAG button     │                      
         │  5. User     ▼────┬────────────────────────────────┘                      <-- Always visible!
     clicks chat 
     access button                  
     ──────────────────────────────────────────────────────────────────
```

## 🔐 Trust Boundaries & Security Considerations

```
Public (Internet)        │       Internal      │         Database         │
                         │   Spring Cloud      │     MySQL + Redis         │
┌───────────────────────┼───────────────┬───────────────────────────────┐
│ Flutter Mobile App    │  Gateway API   │ • User data (encrypted)        │
│ - SSL/TLS             ├─Route Proposals─┼• DNI/CUIT (hashed for         │
│ - WCAG AA colors      │                 │  privacy)                      │
│ - Accessibility features                          │                         │
└───────────────────────┤                 │ • Geolocation data             │
          │ Auth JWT    │                 │ • Project proposals            │
          ├────────────►│                 │ • Chat messages (encryption    │
          │             │                 │  needed for sensitive topics)   │
          │ Error 403   │                 │                                 │
          │ No chat     │                 └───────────────────────────────┘
          └─────────────┤                 Redis Cache:
            │ Auth      │                 • Chat session data (TTL: 24h)
            ├──────────►│                 • Session tokens
            │           │                 • Proposal status states
            │   Route   │                 ⚠️  NEVER cache DNI/CUIT/PII!
            └───────────┤                 Mark as "personal data" in config
                     │                 for GDPR/LGPD Argentina requirements
                     ▼
              Rate Limiting
              JWT Rotation every 15min
              Request logging (PII redacted)

Data Flow - Sensitive Info:
User → Encrypt(AES-256-GCM) → Cache with PII flag = ✗
User → Encrypt + Hash(CBPRF for DNI/CIIT) → Database
```

## 🗂️ Data Model - Extended Schema for Accessibility

```sql
-- Table to track accessibility settings per user
CREATE TABLE accessibility_config (
  user_id BIGINT,
  high_contrast_enabled BOOLEAN DEFAULT FALSE,  
  prefers_color_scheme VARCHAR(50) CHECK (prefers_color_scheme IN ('light','dark','automatic')),
  large_text_mode BOOLEAN DEFAULT FALSE,  
  walkthrough_last_completed DATETIME NOT NULL,
  chat_access_enabled BOOLEAN DEFAULT TRUE NOT NULL, -- WCAG priority: always available!
  screen_reader_compatiable BOOLEAN DEFAULT TRUE,    -- Verify via semantic labels
  touch_target_size INTEGER CHECK (touch_target_size >= 48),
  voice_input_enabled BOOLEAN DEFAULT FALSE,
  custom_color_prefetch VARCHAR(255) NULL, -- User's preferred accessible palette
  
  PRIMARY KEY (user_id)
);

-- Table for chat rooms with direct access tracking  
CREATE TABLE chat_rooms_extended (
  room_id BIGINT,
  project_id BIGINT NOT NULL,
  name VARCHAR(100),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  direct_chat_button_position VARCHAR(50) CHECK (button_position IN ('top','bottom')),
  unread_count INTEGER DEFAULT 0,
  last_message_timestamp DATETIME, -- Visual indicator for accessibility
  
  PRIMARY KEY (room_id)
);

-- Chat quick access tracking (button always visible)
CREATE TABLE chat_access_log (
  user_id BIGINT NOT NULL,
  room_id BIGINT NOT NULL, 
  accessed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  method VARCHAR(20) CHECK (method IN ('direct_button','nav_menu','deep_link')),
  
  FOREIGN KEY (user_id) REFERENCES accessibility_config(user_id),
  -- Usage analytics: when/how users access chat helps us improve WCAG compliance
);

-- Progress tracking for proposal forms with WCAG validation states
CREATE TABLE form_validation_status (
  user_id BIGINT NOT NULL,
  field_name VARCHAR(100),  
  is_valid BOOLEAN NOT NULL,
  wcag_contrast_passed BOOLEAN DEFAULT TRUE, -- Auto-check on color changes
  semantic_label_present BOOLEAN DEFAULT TRUE,
  touch_target_compliant CHECK (touch_target >= 48),
  last_validated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  
  FOREIGN KEY (user_id) REFERENCES accessibility_config(user_id)
);
```

## 🧪 Test Coverage Strategy

### Accessibility Test Matrix

| Test Category | Tool | Description | Priority |
|--------------|------|-------------|-----------|
| Visual Contrast | flutter_color_check | Verify all UI colors meet WCAG AA ratio (4.5:1 min; 7:1 for UI components) | High |
| Touch Targets | accessibility_suite.dart | All interactive elements ≥ 48dp touch area | High |
| Screen Reader Testing | VoiceOver/NVDA + manual tests | Verify semantics labels present and meaningful | High |
| Gesture Accessibility | gesture_test.dart | Pinch-to-zoom, swipe alternatives with haptic feedback | Medium |
| Form Validation | form_auditor.dart | Real-time error messages readable by screen readers | High |
| Chat Direct Access | chat_access_validator.dart | Verify fixed floating button always visible | Critical |
| Localization Testing | localized_auditor.dart | Verify accessibility in both Spanish and English | Medium |

## 📏 Performance Targets (Accessibility-aware)

| Metric | Target | Accessibility Consideration |
|--------|--------|-----------------------------|
| App Launch Time | < 3s | Include walkthrough on first launch only |
| Form Submit Latency | < 1.5s | Progress indicators for users with slow connections |
| Chat Message Delivery | < 500ms | Critical information (emergency reports) priority queued |
| Accessibility Audit Scan | < 2 min | Run locally by user, not on CI/CD every commit |

## 🚀 Deployment Checklist - Accessibility Gate

### Pre-Deployment Checks:
```
□ All primary colors pass WCAG AA contrast ratio ≥ 4.5:1 (UI elements ≥ 7:1)
□ Minimum touch targets of 48dp verified in production build
□ All Interactive Widgets have semantic labels (semanticsLabel parameter set)
□ Direct chat access button present with fixed position (WCAG-compliant colors)
□ Walkthrough onboarding available for first-time users only (not repeated)  
□ Spanish/English text toggling works without breaking accessibility features
□ Voice input toggle available in settings (iOS/Android-specific)
□ All form inputs have progressive disclosure options where applicable
□ Address autocomplete shows province/locality with accessible cascaded dropdowns

Gatekeeper: Run automated scanner → If any check fails, block deployment.
```

## 🔧 Implementation Commands for Team

### Phase 1 - Week 1 (Must Complete Before Any Feature Work):

```bash
cd frontend
flutter pub add flutter_color_check # WCAG validation tool
flutter build apk --release  # Build accessibility-audit branch first!

# Create directory structure
mkdir -p lib/widgets/accessibility
mkdir -p lib/utils/ui_tests
mkdir -p lib/localizations/messages_es_ar

# Generate initial template files
```

### Phase 2 - Week 2 (Chat Quick Access Priority):

```dart
// See frontend/lib/widgets/accessibility/chat_access_button.dart for implementation
```

### Phase 3 - Week 3+ (Iterative Improvements):

- Walkthrough enhancements with step-by-step guidance  
- Advanced accessibility settings (large text mode, custom color schemes)
- Voice input integration for critical user scenarios

---

## 📝 Document History

| Version | Date | Author | Changes |
|---------|------|--------|---------|
| 1.0 | 2026-09-14 | CTO (GStack) | Initial architectural release with WCAG AA compliance plan, accessibility roadmap for Argentine citizen platform usability. Priority focus on chat access button and onboarding walkthrough implementation.

## 📚 References

- **WCAG 2.2 Guidelines**: https://www.w3.org/WAI/WCAG22/quickref/
- **WCAG 2.1 Level AA**: https://www.w3.org/TR/WCAG21/
- **Apple Human Interface Guidelines (Accessibility)**: https://developer.apple.com/design/human-interface-guidelines/accessibility/
- **Material Design Accessibility**: https://material.io/develop/android/collections/accessibility/
- **Flutter Accessibility Guidelines**: https://docs.flutter.dev/ui/accessibility

---

**CTO Note:** This architecture plan prioritizes "no surprises" for Argentine citizens using CivicWorks. Chat quick-access, onboarding walkthroughs, and accessible forms will make the platform genuinely useful to all users regardless of ability. WCAG AA compliance is non-negotiable - we're building public infrastructure; accessibility matters.

**Status:** Architecture Locked → Ready for Staff Engineer Implementation
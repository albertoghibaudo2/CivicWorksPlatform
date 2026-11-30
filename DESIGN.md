# CivicWorks Platform - Accessibility & Usability Design System

## 🎯 Mission Statement

Transform CivicWorks into a fully accessible, easy-to-understand platform for Argentine citizens to participate in public works proposals and municipal governance.

## 📋 Requirements Matrix

| Requirement | Current Status | Status | Priority |
|-------------|----------------|--------|----------|
| Interactive Instructions | ❌ None | `NEW` | High |
| WCAG 2.2 AA Compliance | ⚠️ Partial | `REFACTOR` | High |
| Optimized Data Forms | ⚠️ Basic | `IMPROVE` | Medium |
| Navigation Enhancement | ⚠️ Bottom Nav only | `EXPAND` | Medium |
| Chat Quick Access | ❌ None | `NEW` | High |
| Visual Accessibility | ⚠️ Standard | `HARDEN` | High |

## 🎨 Design System Updates

### Colors - High Contrast WCAG 2.2 AA

```dart
# Base Theme
Color(0xFF1E3A8A),      // Primary Blue (WCAG AA: 4.5:1 on white)
Color(0xFFFFFFFF),     // White text
Color(0xFF475569),     // Secondary Gray
Color(0xFFF1F5F9),     // Background (sufficient contrast with primary)

# Success
Color(0xFF059669),     // Green - WCAG AA: 4.5:1 on light bg

# Error/Danger
Color(0xFFDC2626),    // Red - WCAG AA: 4.5:1 on light bg

# Interactive States
Color(0xFFFFFFFF),      // Hover/active states (WCAG contrast check required)
```

### Typography - Readability Enhanced

```dart
Lato Regular   16px  base text (line-height: 1.6)    # Minimum for legibility
Lato Bold      18px  headings (contrast ratio ≥ 4.5:1)
Lato Medium    12px  small text (WCAG AA compliant if contrast OK)

# Font Sizes by Element
h1           32px    # For proposals and major headings
h2           24px
h3           20px
body         16px
caption      14px
small        12px    # Must meet contrast requirements
```

### Touch Target Sizes (Accessibility Standard)

- **Minimum**: 48x48 dp (Apple/Google HIG standard)
- **Buttons**: 56x56 dp with sufficient padding
- **Form Inputs**: Full clickable area, minimum height 48dp
- **Navigation Items**: Minimum 48dp touch targets

## 📱 Components - Accessibility Requirements

### 1. In-App Walkthrough (Flutter Implementation)

```dart
// Package to use: flutter_riverpod + in_app_review or custom implementation
class OnboardingWidget extends StatelessWidget {
  const OnboardingWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return InteractiveViewer(
      // Pinch-to-zoom support for accessibility
      child: Stack(
        children: [
          // Screenshot-based walkthrough with step indicators
          StepIndicator(),
          // Overlay text instructions with Spanish/English toggle
          InstructionText(textAlign: TextAlign.center),
          // Navigation: Skip button, Next/Previous, Done
          PageController(
            viewportFraction: 1.0, // Full screen for accessibility
          ),
        ],
      ),
    );
  }
}

// Trigger pattern: After first successful action OR via Settings > Accessibility
```

### 2. Accessible Form Widgets

```dart
class AccessibleTextField extends StatelessWidget {
  final String? label;
  final String hint;
  final bool required;
  
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start, // Required for screen readers
      children: [
        // Labels must be explicit (no "field X")
        Text(label ?? '', semanticsLabel: hint),
        
        TextField(
          // autofocus: true should NOT be used unless necessary
          // hintText for guidance
          decoration: InputDecoration(
            hintText: hint,
            enabledBorder: OutlineInputBorder(...),
            focusedBorder: OutlineInputBorder(
              borderSide: BorderSide(color: primaryColor, width: 2.0),
            ),
            errorBorder: OutlineInputBorder(...),
          ),
        ),
      ],
    );
  }
}

// Label hierarchy:
// Primary label (required) → Secondary hint (optional) → Error message (contextual)
```

### 3. Enhanced Navigation Component

```dart
class CivicWorksNav extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return IndexedStack(
      items: [
        MainNavItem(label: 'Propuestas', icon: Icon(Icons.build)), // Create proposal
        MainNavItem(label: 'Discusiones', icon: Icon(Icons.chat), isChat: true, // Quick chat access priority
                    onActivate: () => _navigateToChat()),  // Accessibility: direct path
        MainNavItem(label: 'Mis Proyectos', icon: Icon(Icons.folder)),
      ],
    );
  }

  void _navigateToChat() {
    // Direct route to chat discussions (bypassing home)
    Navigator.pushNamed(context, '/chat');
  }
}
```

## 🗑️ Data Collection Forms

### Required Fields Validation & UX Improvements

#### Citizen Registration Form

```dart
// Progressive disclosure: Show fields only when relevant
class CitizenRegistration extends StatefulWidget {
  @override
  _CitizenRegistrationState createState() => _CitizenRegistrationState();
}

class _CitizenRegistrationState extends State<CitizenRegistration> {
  bool showAddress = false; // Progressive disclosure
  
  void _toggleAddress() {
    setState(() => showAddress = !showAddress);
  }
  
  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          // Basic fields always visible
          AccessibleTextField(label: 'Nombre Completo', hint: 'Tu nombre legal'),
          AccessibleTextField(label: 'Email', type: TextInputType.emailAddress),
          
          // Country dropdown with Argentina-first for UX
          LocalizedCountriesSelector(preselect: 'Argentina'),
          
          // Address fields (progressive disclosure - show only if needed)
          if (showAddress) ...[
            AccessibleTextField(label: 'Calle', hint: 'Número de la calle'),
            AccessibleTextField(label: 'Altura/Calle Complementaria'),
          ],
          
          // DNI with visual character groups
          AccessibleTextField(
            label: 'Documento Nacional (DNI)',
            hint: '00.000.000',
            maxLines: 1,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              FormattingTextInputFormatter.builder(builder: (text) {
                return text.replaceAll(RegExp(r'\D'), '').replaceAllEvery(3, '$&.');
              }),
            ],
          ),
        ],
      ),
    );
  }
}
```

#### Chat Quick-Access Component

```dart
class ChatQuickAccess extends StatelessWidget {
  final List<Project> projects;
  
  @override
  Widget build(BuildContext context) {
    return ExpansionTile(
      leading: Icon(Icons.chat_bubble_outline), // Accessibility: icon + label
      title: Text('Discusiones Activas'),
      children: projects.map((project) => ChatListItem(
        project: project,
        lastMessage: project.lastMessage.at(x => x.timestamp).orDefault(Text('Sin mensajes')),
        messageCount: project.unreadCount, // Visual indicator for accessibility
      )).toList(),
    );
  }
}

// Voice input support (for accessibility):
// - Enable speech recognition in iOS/Android settings
// - Integrate google_speech or flutter_tts for voice commands
```

## 🔍 Accessibility Audit Checklist

### Color Contrast Compliance Tool

Create `pubspec.yaml` dependency on:
- `flutter_color_check` 

Build a Flutter tool to validate colors before deployment:

```yaml
dependencies:
  flutter_color_check: ^2.0.0
```

### Automation Testing Strategy

Test suite for accessibility (run as part of CI/CD):

```dart
void main() {
  testWidgets('Check color contrast', (tester) async {
    await tester.pumpWidget(WaitApp()); // Verify WCAG AA compliance
    
    expect(find.text('Error'), hasContrastRatio(wcag: .7)); // At least AA
  });
}
```

### Screen Reader Support Audit

- All widgets must have explicit `semanticsLabel`
- Dynamic colors via `Container` with color property (not named) - ❌ forbidden
- Use `Text.rich` for emoji in Spanish/English contexts

## 📱 Gesture Accessibility

| Pattern | Alternative | Implementation Priority |
|---------|------------|------------------------|
| Swipe gestures | Explicit buttons + haptic feedback | Medium |
| Pinch-to-zoom | Double-tap zoom controls | High |
| Long-press menus | Direct menu button with label | Medium |

## 🌐 Localization - Spanish Accessibility Notes

```dart
// Common accessibility-friendly terminology (Argentina):
// ❌ "Subir documento" → ✅ "Adjuntar documento" (more explicit)
// ❌ "Buscar" → ✅ "Explorar" or "Encontrar proyectos cercanos"
// ❌ "Chat" → ✅ "Hablar en equipo" or "Discusión vecinal"

const messages = {
  'es_AR': {
    'error_submit': 'No se pudo enviar. Intentá nuevamente.',
    'success_save': '¡Guárdalo! Tus datos están correctamente guardados.', // Friendly tone
    'field_required': '*Este campo es obligatorio', // Star indicator for screen readers
  },
};
```

## 📁 File Structure

```dart
frontend/lib/widgets/accessibility/
├── onboarding_walkthrough.dart       # Main walkthrough widget
├── accessible_form_field.dart        # Reusable form component
├── chat_access_button.dart           # Persistent chat button (floating)
└── accessibility_settings_screen.dart # Toggle settings: high contrast, larger text

frontend/lib/utils/color_checker.dart # WCAG contrast checker utility
frontend/lib/localizations/accessibility_messages.dart # Localized accessibility texts
```

## ✅ Implementation Priority - Roadmap

### Phase 1: Immediate Impact (Week 1-2)
- ✅ Add `onboarding_walkthrough` after first login
- ✅ Implement floating chat access button (fixed position, WCAG compliant)
- ✅ Validate existing colors against WCAG AA tool
- ✅ Fix form labels with explicit semantics

### Phase 2: Enhanced Usability (Week 3-4)
- ✅ Progressive disclosure for complex forms  
- ✅ Chat quick-access from home screen (top priority button in nav)
- ✅ Voice input toggle in accessibility settings

### Phase 3: Advanced Accessibility (Week 5+)
- ✅ Speech recognition for form inputs
- ✅ Screen reader test automation suite
- ✅ Custom high-contrast theme variant

## 🚫 Anti-Patterns to Avoid

```dart
// ❌ This is an anti-pattern: Implicit semantics through icons only
Widget badIconButton() {
  return IconButton(  // Missing semantic label for some screen readers!
    icon: Icon(Icons.help),  // Screen reader reads "button" without context
    onPressed: ...);
}

// ✅ Fix with explicit labels:
Widget goodIconButton() {
  return GestureDetector(  // Full touch feedback
    onTap: ...,
    child: IntrinsicWidth(48) {
      Text('Necesito ayuda', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold));  // Semantic label!
    },
  );
}
```

---

**Document Version**: 1.0 | **Last Updated**: 2026-09-14  
**Maintainer**: CTO, CívicaWorks Platform  
**Accessibility Standard**: WCAG 2.2 AA (Target) | WCAG 2.1 A (Minimum)
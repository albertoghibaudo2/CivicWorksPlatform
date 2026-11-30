# Walkthrough: Revisión y Corrección del Frontend Flutter — CivicWorks Platform

## Diagnóstico

Al ejecutar `flutter analyze`, se encontraron **158 issues** incluyendo **15 errores de compilación bloqueantes** distribuidos en dos archivos principales.

---

## Errores Corregidos

### 1. `home_screen.dart` — Errores de referencia y sintaxis

| Problema | Causa | Solución |
|---|---|---|
| `url_launcher.dart` no encontrado | Paquete `url_launcher` no estaba en `pubspec.yaml` | Agregado `url_launcher: ^6.2.0` |
| `api.init()` no definido | `ApiService` no tenía método `init()` | Reemplazado por `api.fetchProjects()` |
| `api.currentUser` no definido | Faltaba getter en `ApiService` | Agregado getter `User? get currentUser` |
| `api.isLoading` no definido | Faltaba estado de carga en `ApiService` | Agregado `bool _isLoading` + getter |
| `p.scope` no definido | `Project` model no tenía campo `scope` | Agregado campo `scope` con parse desde JSON |
| Sintaxis de Widget rota (lines 167–169) | `children` anidados mal estructurados | Reescrito el árbol de widgets limpiamente |
| `_handlePayment` indefinida | Función referenciada pero no declarada | Implementada como función top-level con `url_launcher` |
| `user.name` y `user.residency` no definidos | `User` model usa `fullName` y `locality` | Agregados getters alias en `user_model.dart` |

### 2. `onboarding_walkthrough.dart` — Múltiples errores críticos

| Problema | Causa | Solución |
|---|---|---|
| `_cachedOnboardingStatus` duplicado | Campo declarado dos veces | Reescrito el archivo eliminando duplicado |
| `_pageController.dispose()` nullable crash | `PageController?` invocado sin null check | Cambiado a `_pageController?.dispose()` |
| `FloatingActionButton.hero()` inexistente | Método no existe en Flutter | Reemplazado por `FloatingActionButton.extended()` con `heroTag` |
| `Colors.blue.shade700` en `const` | Las propiedades `.shade` no son constantes | Eliminada restricción `const` del contexto |
| `hasCompletedOnboarding` indefinido | Variable inexistente | Reemplazado por `_cachedOnboardingStatus == true` |
| `ShapeDecoration` asignada a `Widget?` | Tipos incompatibles en `SizedBox` child | Reescrito `_buildIndicator()` con `Container` + `BoxDecoration` |
| `_pageController.jumpToPage()` nullable crash | Llamadas sin null check | Cambiado a `_pageController?.jumpToPage()` |
| `borderRadius` parámetro inexistente en `StadiumBorder` | API incorrecta | `StadiumBorder` no acepta `borderRadius`, reemplazado por `BorderRadius.circular()` en `Container` |

### 3. Dependencias agregadas

| Dependencia | Versión | Motivo |
|---|---|---|
| `url_launcher` | `^6.2.0` | Abrir MercadoPago init_point URL en navegador externo |
| `cupertino_icons` | `^1.0.8` | Eliminar warning de fuente CupertinoIcons faltante en build web |

### 4. `api_service.dart` — Funcionalidades faltantes

- Agregados getters `isLoading`, `currentUser` que `HomeScreen` usaba
- Agregado manejo de estado `_isLoading` con `notifyListeners()` en `fetchProjects()`
- Agregado método `voteProject(int projectId)` (alias de `sponsorProject`)

### 5. `project_model.dart` — Campo `scope` faltante

El campo `scope` era central para el filtrado por pestaña (Municipal/Provincial/Nacional) pero no existía en el modelo Dart. Se agregó con deserialización desde JSON y valor default `'LOCAL'`.

### 6. `user_model.dart` — Getters alias

Agregados getters `name` (→ `fullName`) y `residency` (→ `locality`) para compatibilidad con pantallas existentes.

---

## Resultado de Verificación

### `flutter analyze`
- **Antes**: 158 issues — 15 `error`, 25 `warning`, 118 `info`
- **Después**: 115 issues — **0 `error`**, 20 `warning`, 95 `info`

### `flutter build web`
```
√ Built build\web
```
El frontend compila y genera el bundle web correctamente.

### Issues restantes (no bloqueantes)
- `info`: `prefer_const_constructors`, `avoid_print`, `deprecated_member_use` (`withOpacity` → `.withValues()`) — mejoras de estilo, no afectan funcionalidad
- `warning`: imports no usados en tests — archivos de testing menores
- `warning`: `file_picker` sin implementación inline para linux/macos/windows — comportamiento normal del paquete cuando se usa para web

---

## Archivos Modificados

| Archivo | Cambio |
|---|---|
| [`pubspec.yaml`](file:///D:/Proyecto/CivicWorksPlatform/frontend/pubspec.yaml) | +`url_launcher`, +`cupertino_icons` |
| [`home_screen.dart`](file:///D:/Proyecto/CivicWorksPlatform/frontend/lib/screens/home_screen.dart) | Reescrito — eliminados errores de sintaxis, referencias y método `init()` |
| [`onboarding_walkthrough.dart`](file:///D:/Proyecto/CivicWorksPlatform/frontend/lib/widgets/accessibility/onboarding_walkthrough.dart) | Reescrito — 14 errores de compilación corregidos |
| [`api_service.dart`](file:///D:/Proyecto/CivicWorksPlatform/frontend/lib/services/api_service.dart) | +`isLoading`, +`currentUser`, +`voteProject`, manejo de estado en `fetchProjects` |
| [`project_model.dart`](file:///D:/Proyecto/CivicWorksPlatform/frontend/lib/models/project_model.dart) | +campo `scope` con deserialización JSON |
| [`user_model.dart`](file:///D:/Proyecto/CivicWorksPlatform/frontend/lib/models/user_model.dart) | +getters `name` y `residency` como alias |

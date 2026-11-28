# Semantic Theme Guidelines

This document establishes the semantic color usage standards for Have to Study. UI components must exclusively reference these semantic variables to ensure visual consistency, correct contrast, and reactivity between Light and Dark themes.

---

## Architecture Overview

The application uses a hybrid theme architecture:
1. **`AppColorTheme` (via `ThemeExtension<AppColorTheme>`)**: Dynamic, theme-reactive semantic colors accessible on any widget via `context.colors.<property>`.
2. **`AppColors`**: Static brand identity tokens, fixed category hues, and academic event type colors.
3. **Adaptive Subject Colors (`SubjectModel.displayColor(bool isDark)`)**: Luminance-adjusted subject tokens providing high contrast in dark mode.

---

## Semantic Color Tokens

### 1. Dynamic Surface & Content Tokens (`context.colors`)

| Property | Light Theme Role | Dark Theme Role | Semantic Usage |
|---|---|---|---|
| `colors.background` | Light slate blue-gray (`#F4F7FC`) | Deep navy slate (`#0F172A`) | Scaffold background, route canvas, full-screen backdrops. |
| `colors.surface` | Pure white (`#FFFFFF`) | Elevated dark slate (`#1E293B`) | Cards, dialogs, bottom sheets, elevated containers, navigation bars. |
| `colors.surfaceVariant` | Soft cool gray (`#EDF2F7`) | Muted slate (`#334155`) | Nested containers, segmented control tracks, stepper backgrounds, search input fills, chip backgrounds. |
| `colors.textPrimary` | Deep charcoal (`#1E2638`) | Crisp off-white (`#F8FAFC`) | High-emphasis typography: headings, screen titles, primary values, active tab labels. |
| `colors.textSecondary` | Medium slate gray (`#6B7280`) | Soft steel gray (`#94A3B8`) | Medium-emphasis typography: subtitles, metadata, secondary descriptions, inactive control labels. |
| `colors.textMuted` | Light slate gray (`#9CA3AF`) | Dim slate (`#64748B`) | Low-emphasis typography: placeholder hints, trailing timestamps, unselected icon states. |
| `colors.border` | Subtle gray outline (`#E2E8F0`) | Slate boundary (`#334155`) | Card borders, dividers, text field outlines, container frames. |
| `colors.isDark` | `false` | `true` | Boolean flag for conditional contrast and opacity adjustments. |

---

### 2. Brand & Category Tokens (`AppColors`)

| Constant | Semantic Role | Foreground Usage | Background / Container Usage |
|---|---|---|---|
| `AppColors.primary` | Core brand identity | Primary button fills, active brand accents in light mode. | Elevated buttons, active toggle chips, primary badges. |
| `AppColors.primaryDark` | Deep brand shade | Hover/pressed states for primary actions. | — |
| `AppColors.primaryLight` | Subtle brand tint | — | Selected badge/pill and navigation indicator backgrounds in light mode. |
| `AppColors.primaryOnDark` | High-contrast dark-mode brand coral | Active tab labels/icons, links, and primary text accents on dark surfaces (`#1E293B` / `#0F172A`). | — |
| `AppColors.success` / `AppColors.successOnDark` | Positive state / Completion | Checkmarks, completed status text, on-schedule tags. | `AppColors.successLight` (light) / `alpha: 0.22` (dark). |
| `AppColors.warning` / `AppColors.warningOnDark` | Alert / Imminent deadline | Warning icons, due-soon labels, priority stars. | `AppColors.warningLight` (light) / `alpha: 0.22` (dark). |
| `AppColors.danger` / `AppColors.dangerOnDark` | Destructive / Overdue | Delete actions, overdue notices, validation errors. | `AppColors.dangerLight` (light) / `alpha: 0.22` (dark). |
| `AppColors.info` / `AppColors.infoOnDark` | Information & Unbounded mode | Unbounded timer accents, informational callouts. | `AppColors.infoLight` (light) / `alpha: 0.22` (dark). |
| `AppColors.indigo` / `AppColors.indigoOnDark` | Calendar & secondary accents | Calendar today highlight, neutral-cool badges. | `AppColors.indigoLight` (light) / `alpha: 0.22` (dark). |
| `AppColors.purple` / `AppColors.purpleOnDark` | Focus milestone | Milestone metrics, special achievements. | `AppColors.purpleLight` (light) / `alpha: 0.22` (dark). |
| `AppColors.teal` / `AppColors.tealOnDark` | Local privacy & calm | Shield icons, local storage badges, break phases. | `AppColors.tealLight` (light) / `alpha: 0.22` (dark). |

---

### 3. Academic Event Type Tokens (`AppColors`)

| Constant | Event Type | Foreground Color | Background / Tint Role |
|---|---|---|---|
| `AppColors.exam` | Exam / Evaluation | `AppColors.exam` | Light: `AppColors.examLight`; Dark: `AppColors.exam.withValues(alpha: 0.22)`. |
| `AppColors.assignment` | Assignment / Homework | `AppColors.assignment` | Light: `AppColors.assignmentLight`; Dark: `AppColors.assignment.withValues(alpha: 0.22)`. |
| `AppColors.activity` | Workshop / Activity | `AppColors.activity` | Light: `AppColors.activityLight`; Dark: `AppColors.activity.withValues(alpha: 0.22)`. |

---

## UI Component Color Reference

### 1. Screen & Scaffolding
- **Scaffold background:** `colors.background`
- **AppBar background:** `colors.background` (elevation `0`)
- **AppBar title & icons:** `colors.textPrimary`
- **System Navigation Bar:** `colors.surface` via `AnnotatedRegion<SystemUiOverlayStyle>`

### 2. Cards & Elevation Hierarchy
- **Level 1 Surface (Cards, list items, modal surfaces):**
  - Background: `colors.surface`
  - Border: `Border.all(color: colors.border)` (avoid combining 1px borders with wide drop shadows or one-sided thick stripes; standard card radius is `16px`, modal top radius is `24px`).
- **Level 2 Surface (Nested containers, stepper controls, segmented tracks):**
  - Background: `colors.surfaceVariant`
  - Border: none or `colors.border`

### 3. Adaptive Navigation (`NavigationBar` & `NavigationRail`)
- **Compact (`< 640dp`):** Material 3 `NavigationBar` on `colors.surface` with top border `colors.border` and pill indicator (`AppColors.primaryLight` / `AppColors.primary.withValues(alpha: 0.24)`).
- **Medium / Expanded (`>= 640dp`):** Material 3 `NavigationRail` on `colors.surface` with right border `colors.border` paired with `ResponsiveContent` max-width containers.
- **Active Item (icon & text):** `AppColors.primaryAdaptive(colors.isDark)`
- **Inactive Item (icon & text):** `colors.textSecondary`

### 4. Interactive Buttons & Controls
- **Filled / Primary Button (`ElevatedButton`):**
  - Background: `AppColors.primary`
  - Foreground / Text: `Colors.white`
- **Outlined Button (`OutlinedButton`):**
  - Border & Foreground: `AppColors.primary`
  - Background: `Colors.transparent`
- **Text Button (`TextButton`):**
  - Foreground: `AppColors.primary` or `colors.textSecondary`
- **Numeric Stepper / Counter Controls:**
  - Container background: `colors.surfaceVariant`
  - Increment/decrement icons: `colors.isDark ? Color(0xFF818CF8) : AppColors.primary`
  - Value text: `colors.textPrimary`

### 5. Form Fields & Inputs (`TextField`)
- **Fill / Container:** `colors.surfaceVariant` (or `colors.surface` on nested cards)
- **Border (enabled):** `OutlineInputBorder(borderSide: BorderSide(color: colors.border))`
- **Border (focused):** `OutlineInputBorder(borderSide: BorderSide(color: AppColors.primary, width: 1.5))`
- **Text:** `colors.textPrimary`
- **Placeholder / Hint:** `colors.textMuted`
- **Prefix / Suffix Icons:** `colors.textMuted`

### 6. Badges, Tags & Status Indicators
- **Centralized Component:** Always use `AppChip` (`lib/shared/widgets/app_chip.dart`) for chips, badges, tags, and status indicators.
- **Adaptive tint pattern:**
  - Light mode: use `<Color>Light` (e.g. `AppColors.warningLight`).
  - Dark mode: use `<Color>.withValues(alpha: 0.22)` over dark surface.
- **Label / Icon:** matching saturated token (e.g. `AppColors.warning` or adaptive counterpart).

### 7. Subject Identity Colors
- Always obtain via `subject.displayColor(colors.isDark)` rather than raw `subject.color`.
- Dark mode maps deep indigo, dark blue, and low-luminance tones to high-contrast pastel variants for legible borders, icons, and badges.

---

## Prohibited Practices

- **Never hardcode hex values** (`#FFFFFF`, `0xFF1E293B`, etc.) in widget build methods. Reference `colors.<property>` or `AppColors.<property>` exclusively.
- **Never use deprecated Flutter ColorScheme properties** (such as `background`, `onBackground`, `surfaceVariant` on ColorScheme).
- **Never read static mutable color states.** Always access theme extension via `context.colors`.

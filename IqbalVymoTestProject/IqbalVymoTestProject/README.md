# Lead Capture Dynamic Form & Design System

A config-driven dynamic form engine and modular design system built in Swift & SwiftUI for iOS. The architecture separates the reusable UI design system (organized as an independent local Swift Package) from the lead capture business domain, leveraging MVVM, pure-function validation, and adaptive responsive layouts.

---

## Highlights

- **Config-Driven Architecture**: Form fields are generated dynamically from an array of declarative configurations—no hardcoded inputs on screen. Adding a field requires only adding a config item.
- **Independent Design System (SPM)**: Zero dependencies on domain logic or lead capture models. Shipped as a local Swift package (`Packages/DesignSystem`).
- **Responsive Layouts**:
  - **Compact (iPhone SE / iPhone 16 / 17)**: Single-column full-width inputs, automatic safe-area handling, and keyboard avoidance that keeps focused inputs centered above the keyboard.
  - **Regular (iPad / Wide Displays / Split View)**: Adaptive two-column grid layout. Full Name & Email share a row, Lead Type & Company Name share a row, notes and consent span full width.
- **Pure-Function Validation**: Rules (`required`, `email`, `exactLength(10)`, `digitsOnly`, `maxLength(200)`) are evaluated independently of SwiftUI views on both blur and submit. Invisible fields (e.g. conditional company name) are never validated and never block submission.
- **Reactive Visibility**: Toggling Lead Type between "Individual" and "Company" smoothly presents or dismisses the Company Name field with reactive state cleanup.
- **Zero Third-Party Dependencies**: Pure native SwiftUI, Combine, and Foundation.

---

## Requirements & Environment

- **macOS**: Sonoma 14.0+ / Sequoia 15.0+
- **Xcode**: 15.0+ / 16.0+
- **Deployment Target**: iOS 16.0+
- **Swift**: 5.9+ / 6.0+

---

## How to Install and Run on the iOS Simulator

### Option 1: Running via Xcode (Recommended)
1. Open the Xcode project from the workspace:
   ```bash
   open IqbalVymoTestProject.xcodeproj
   ```
2. In the top toolbar, ensure the **IqbalVymoTestProject** scheme is selected.
3. Choose any iOS Simulator device:
   - For **Compact / Single-Column**: e.g., **iPhone 16**, **iPhone 17**, or **iPhone SE (3rd generation)**.
   - For **Regular / Two-Column**: e.g., **iPad Pro (11-inch / 13-inch)** or **iPad Air**.
4. Press `Cmd + R` (or click the **Play** button) to build and run.

### Option 2: Running via Terminal (CLI)
You can build the app directly from your terminal using `xcodebuild`:
```bash
xcodebuild -scheme IqbalVymoTestProject \
  -sdk iphonesimulator \
  -destination "generic/platform=iOS Simulator" \
  build CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO
```

---

## Folder Layout

The project strictly decouples reusable UI components from business domain logic:

```
IqbalVymoTestProject/
├── Packages/
│   └── DesignSystem/                         # Reusable Design System (Local SPM Package)
│       ├── Package.swift                     # SPM Manifest (iOS 16+, macOS 13+)
│       └── Sources/DesignSystem/
│           ├── Tokens/                       # Design Tokens
│           │   ├── ColorTokens.swift         # DSColors (adaptive light/dark palette & halos)
│           │   ├── SpacingTokens.swift       # DSSpacing & DSRadius (8-pt baseline)
│           │   ├── TypographyTokens.swift    # DSTypography (dynamic type scale)
│           │   └── BreakpointTokens.swift    # DSBreakpoints (twoColumnMinWidth = 600pt)
│           ├── Atoms/                        # Reusable Input Atoms
│           │   ├── DSTextInput.swift         # Single-line text/email/phone input atom with limit & counter
│           │   ├── DSTextArea.swift          # Multiline textarea with character counter
│           │   ├── DSSelect.swift            # Dropdown menu select atom with focus & haptics
│           │   ├── DSCheckbox.swift          # Accessible spring-animated checkbox atom
│           │   └── DSButton.swift            # Primary/secondary button atom with spring press physics
│           ├── Components/                   # Compound Components
│           │   └── DSFormField.swift         # Field container (Label, Control slot, Hint, Error)
│           └── Layout/                       # Adaptive Layout Containers
│               └── DSResponsiveFormLayout.swift # GeometryReader & breakpoint observer (600pt)
│
├── IqbalVymoTestProject/                     # Lead Capture Feature Domain & App
│   ├── IqbalVymoTestProjectApp.swift         # App entry point (@main)
│   ├── ContentView.swift                     # Root view presenting LeadCaptureView
│   ├── Assets.xcassets/                      # App icon and accent color sets
│   └── Features/
│       └── LeadCapture/                      # Lead Capture Domain
│           ├── Config/
│           │   └── LeadFormConfig.swift      # Declarative field configurations
│           ├── Models/
│           │   ├── FieldConfig.swift         # Field schema model (name, type, validations, span)
│           │   ├── FieldType.swift           # text, email, select, textarea, checkbox
│           │   ├── ValidationRule.swift      # required, email, exactLength, digits, maxLength
│           │   ├── FieldVisibilityRule.swift # Dynamic visibility predicates (.always, .matches)
│           │   └── FormValue.swift           # Type-safe value wrapper (.text, .bool)
│           ├── Validation/
│           │   └── FormValidator.swift       # Pure-function validation engine
│           ├── ViewModels/
│           │   └── LeadCaptureViewModel.swift# MVVM state, validation & submission
│           └── Views/
│               ├── LeadCaptureView.swift     # Main responsive form screen
│               └── Components/
│                   ├── DynamicFormFieldRenderer.swift # Maps FieldConfig types to DS Atoms
│                   └── SubmissionResultCard.swift     # Choreographed submitted values view
```

---

## Where Components Live

| Responsibility | Location | Description |
|---|---|---|
| **Design Tokens** | `Packages/DesignSystem/Sources/DesignSystem/Tokens/` | `ColorTokens.swift`, `SpacingTokens.swift`, `TypographyTokens.swift`, `BreakpointTokens.swift` |
| **Reusable Atoms** | `Packages/DesignSystem/Sources/DesignSystem/Atoms/` | `DSTextInput.swift`, `DSTextArea.swift`, `DSSelect.swift`, `DSCheckbox.swift`, `DSButton.swift` |
| **Field Component** | `Packages/DesignSystem/Sources/DesignSystem/Components/` | `DSFormField.swift` (manages label, control slot, optional hint, and animated error under field) |
| **Form Layout Container** | `Packages/DesignSystem/Sources/DesignSystem/Layout/` | `DSResponsiveFormLayout.swift` (observes width vs 600pt breakpoint, safe area, and scroll) |
| **Form Config** | `IqbalVymoTestProject/Features/LeadCapture/Config/` | `LeadFormConfig.swift` (declarative field definitions) |
| **Validation Rules Engine** | `IqbalVymoTestProject/Features/LeadCapture/Validation/` | `FormValidator.swift` (pure functional rule evaluation of config + values) |
| **ViewModel** | `IqbalVymoTestProject/Features/LeadCapture/ViewModels/` | `LeadCaptureViewModel.swift` (MVVM orchestration, reactive visibility, submission) |
| **Main Form Screen** | `IqbalVymoTestProject/Features/LeadCapture/Views/` | `LeadCaptureView.swift` (handles responsive layout, focus scroll, and submission transition) |

---

## How MVVM is Implemented

The application strictly follows the Model-View-ViewModel (MVVM) architecture:

```
 ┌──────────────────────┐
 │   LeadFormConfig     │ ── Declares form schema & validation rules
 └──────────┬───────────┘
            ▼
 ┌──────────────────────┐        binds / actions        ┌──────────────────────┐
 │ LeadCaptureViewModel │ ◀───────────────────────────▶ │   LeadCaptureView    │
 └──────────┬───────────┘                               └──────────┬───────────┘
            │                                                      │
            │ delegates                                            │ renders via
            ▼                                                      ▼
 ┌──────────────────────┐                               ┌──────────────────────┐
 │    FormValidator     │ (Pure function)               │     DesignSystem     │
 └──────────────────────┘                               │ (Atoms, Tokens, Field)│
                                                        └──────────────────────┘
```

1. **State Ownership (`LeadCaptureViewModel`)**:
   - `values`: Dictionary of active user inputs keyed by field name (`[String: FormValue]`).
   - `errors`: Active validation error messages keyed by field name (`[String: String]`).
   - `touchedFields`: Set of field names that have been blurred or interacted with.
   - `visibleFields`: Computed property filtering fields dynamically using `FormValidator.isVisible(field:values:)`.
   - `submittedEntries`: Populated upon successful validation; triggers smooth transition to `SubmissionResultCard`.
   - `isSubmitting`: Controls button loading state and provides smooth asynchronous submission handling.

2. **Pure-Function Validation Engine (`FormValidator`)**:
   - Resides in a single decoupled module (`FormValidator.swift`).
   - Stateless pure functions:
     ```swift
     FormValidator.validateAll(configs: [FieldConfig], values: [String: FormValue]) -> [String: String]
     FormValidator.validateField(config: FieldConfig, value: FormValue?, values: [String: FormValue]) -> String?
     FormValidator.isVisible(field: FieldConfig, values: [String: FormValue]) -> Bool
     ```
   - **Validate on Blur**: When a field loses focus, `onFieldBlur(_:)` marks the field as touched and updates errors for that field.
   - **Validate on Submit**: Tapping Submit marks all visible fields as touched, runs `validateAll()`, and populates all current errors.
   - **Blocking Invalid Submission**: If `allErrors` is not empty, submission is blocked, error haptics fire, and every error is presented under its respective field.
   - **Conditional Field Rule**: Invisible fields (e.g. `companyName` when `leadType` is `"Individual"`) are bypassed and never block submission.

3. **Views Stay Free of Lead-Specific Logic**:
   - `LeadCaptureView` and `DynamicFormFieldRenderer` contain zero hardcoded validation logic. Everything is passed through `FieldConfig` properties (`validations`, `maxCharacters`, `onlyDigits`, `keyboard`, `autofill`).

---

## How the Local Swift Package is Integrated

- The design system lives in `Packages/DesignSystem` as a standalone Swift package with its own `Package.swift`.
- In `IqbalVymoTestProject.xcodeproj`, it is added as a local Swift package reference (`XCLocalSwiftPackageReference` pointing to `Packages/DesignSystem`).
- Linked into the app target via `PBXFrameworksBuildPhase` (`DesignSystem` target).
- `DesignSystem` has **zero dependencies** on domain models, lead capture views, or business logic, allowing it to be reused across different features or applications.

---

## Which Files Own the Compact and Regular-Width Layouts

Responsiveness is coordinated cleanly across two layers:

1. **`Packages/DesignSystem/Sources/DesignSystem/Layout/DSResponsiveFormLayout.swift`**:
   - Measures available viewport width via `GeometryReader`.
   - Compares width against `DSBreakpoints.twoColumnMinWidth` (**600 pt**).
   - If width $\ge$ 600 pt: Sets `isRegularWidth = true`, centers the form card, and clamps maximum width to `DSBreakpoints.maxFormContentWidth` (**860 pt**).
   - If width $<$ 600 pt: Sets `isRegularWidth = false`, utilizing the full available screen width with standard margins.
   - Encloses the form in a native `ScrollView` with `.scrollDismissesKeyboard(.interactively)`.

2. **`IqbalVymoTestProject/Features/LeadCapture/Views/LeadCaptureView.swift`**:
   - **Compact Layout (< 600 pt)**:
     - Implemented by `compactFormStack`: Renders all visible fields in a vertical stack (`VStack(spacing: DSSpacing.md)`).
     - Every field takes full width for comfortable touch targets on iPhone.
   - **Regular Layout ($\ge$ 600 pt)**:
     - Implemented by `regularWidthFormGrid` and `computeRegularRows()`: Pairs consecutive `.half` fields into two-column rows (`HStack`).
     - **Full Name** and **Email Address** share row 1.
     - **Lead Type** and **Company Name** (when visible) share row 2. If Company Name is hidden, Lead Type cleanly spans half the row with a balanced spacer.
     - **Phone**, **Notes**, and **Consent** have `columnSpan = .full` and span across both columns.

---

## Device Responsiveness & Keyboard Avoidance (FAQ)

### Is the UI responsive across all kinds of devices?
**Yes.** The UI adapts seamlessly to every iOS form factor:
- **Small iPhones (iPhone SE 2nd/3rd Gen - 375 pt)**: Full-width single-column layout with safe area insets and scrollable form container.
- **Standard iPhones (iPhone 15 / 16 / 17 - 393 pt)**: Full-width single-column layout with fluid vertical spacing.
- **Large iPhones (iPhone 16 / 17 Pro Max - 430 pt / 440 pt)**: Full-width single-column layout with proportional margins.
- **iPads (iPad mini, iPad 11", iPad Pro 13")**: Switches automatically to the 2-column grid layout, centered up to an 860 pt max-width.
- **iPad Multitasking / Split View**: Responds dynamically—when dragged to a narrow split view (< 600 pt), it adapts to single-column; when widened ($\ge$ 600 pt), it smoothly transitions to two-column.

### Does the focused field stay above the keyboard?
**Yes.** Handled through three coordinated mechanisms:
1. **`ScrollViewReader` & `scrollTo(active, anchor: .center)`**: In `LeadCaptureView.swift`, the view tracks `@FocusState private var focusedField: String?`. When any field is focused, `onChange(of: focusedField)` immediately scrolls that input to `.center` with a smooth spring animation (`.spring(response: 0.38, dampingFraction: 0.82)`), ensuring it remains above the software keyboard.
2. **Interactive Scroll Dismissal**: Users can swipe down anywhere on the form to dismiss the keyboard interactively (`.scrollDismissesKeyboard(.interactively)`).
3. **Keyboard Toolbar "Done" Action**: A navigation toolbar item provides a prominent "Done" button to dismiss the keyboard at any time.

---

## Out of Scope

As per the requirements, the following areas are intentionally out of scope:
- Backend integration or API development (submission is handled client-side via state transition).
- Authentication or user sessions.
- Database persistence (CoreData, SwiftData, Realm).
- Third-party UI libraries or form libraries (built 100% with native SwiftUI and Foundation).
- Additional form controls beyond the specified field configurations.

---

## How This Project Fulfills Review Criteria

1. **Responsiveness**: Single column on narrow iPhones, adaptive two-column grid on wide displays ($\ge$ 600 pt), focused field automatically centered above the keyboard, safe area handling.
2. **Folder Structure**: Clean separation—`Packages/DesignSystem` contains all tokens, atoms, and field layout containers; `Features/LeadCapture` encapsulates domain config, models, validator, ViewModel, and views.
3. **Architecture**: Adding a field only requires adding a `FieldConfig` entry. The form maps types to SwiftUI atoms dynamically. Validation is a pure function of config and values. UI components stay free of lead-specific rules.
4. **SwiftUI & MVVM**: Unidirectional data flow, clean `@StateObject`, `@Published`, `@FocusState`, and clear separation of views from business logic.
5. **Modularity**: Fully independent local SPM package (`DesignSystem`) linked cleanly to the app target.

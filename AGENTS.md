---
alwaysApply: true
---
# SwiftUI Project Rules — iOS 18+ (Core)

## 0) Scope & Principles
- Goal: Clean, maintainable **SwiftUI** app with clear layering and minimal ceremony.
- **Presentation layer = MVVM** throughout. Views are declarative; ViewModels own state and side-effects.
- Keep changes **small and focused**; avoid unrelated refactors unless asked.
- Prefer **Apple system APIs**; add third-party only if explicitly requested.

## 1) Platform & Build
- Minimum iOS: **18+**. Swift: **5.10+**.
- Build with **Xcode**. Prefer **Swift Package Manager** for any future deps.
- Try not to introduce new warnings (no lint/format tooling required).

## 2) Hard Constraints (Do NOT do these)
- ❌ **UIKit-first UI**. Use SwiftUI by default. Only bridge UIKit via `UIViewControllerRepresentable`/`UIViewRepresentable` when explicitly needed.
- ❌ **Storyboards/XIBs** (except LaunchScreen).
- ❌ **Tests** (unit/UI). Do not add.
- ❌ **SwiftLint/SwiftFormat**, **Localization/SwiftGen**, **Privacy Manifests**, **Instruments notes**, **Accessibility scaffolding**, **PR templates/checklists** (unless explicitly requested).

## 3) Architecture & Boundaries
- Pattern: **MVVM (Presentation)**. Business logic is outside Views.
- **Views (SwiftUI)**: pure rendering from **immutable inputs** and **observable state**. No networking, persistence, or business rules.
- **ViewModels** (`@MainActor`, `ObservableObject`): hold `@Published` state, orchestrate use-cases/services, expose intent methods. No UIKit imports.
- **State flow**: User action → View calls VM intent → VM updates state (and performs async work) → View re-renders.
- **Navigation**: Prefer **`NavigationStack` + `NavigationPath`** with a small `Route` enum/struct. Keep routing state in a dedicated VM or the screen container VM.
- **Services**: protocol-first (`NetworkClient`, `ImageLoader`, `SettingsStore`, etc.). Pure Swift modules.
- **DI**: initializer injection into VMs and Services; avoid global singletons (scoped caches OK if encapsulated).

## 4) Concurrency
- Prefer **async/await** and structured concurrency.
- UI-facing code and all VMs are **`@MainActor`**.
- Support **cancellation** (check `Task.isCancelled`; bubble up).
- Use **GCD** only for legacy bridging; prefer `Task {}` + `await`.

## 5) SwiftUI UI & Layout
- Containers: `NavigationStack`, `List`, `ScrollView`, `LazyVGrid/HGrid`, `Form` where appropriate.
- Diffing is built-in; avoid manual identity juggling unless needed (`Identifiable` helps).
- Styling: central **DesignSystem** (colors/typography/spacing), reusable **ViewModifiers**, and small **Component** views.
- Images: `AsyncImage` or a custom `ImageLoader` service surfaced to Views via VM.
- State in Views: `@State` for local ephemeral state, `@StateObject` for owning a VM, `@ObservedObject` for injected VMs, `@EnvironmentObject` only for truly global app state.
- Avoid heavy logic in `body`; move to VM or helpers. Prefer small subviews.

## 6) Navigation & Deep Links
- All navigation is driven by **route state** (e.g., `@Published var path: NavigationPath` or `@Published var route: Route?`) owned by a VM.
- Deep link router parses URL → maps to **Route** → updates the correct VM/path. Parsing/mapping is isolated.

## 7) Networking
- Transport: `URLSession` with **async/await**.
- Build URLs via `URLComponents` (no string concatenation for queries).
- Models: separate **DTOs** (API) from **domain** models; map via dedicated mappers.
- Decoding: one configured `JSONDecoder` (date/key strategies) reused across clients.
- Errors: strongly-typed error enums; never use `fatalError` for recoverable flows.
- Images: shared `ImageLoader` with in-memory cache + cancellation; prioritize visible work.

## 8) Persistence
- SwiftData: For Saving Journals
- Keychain: credentials/tokens via a tiny typed wrapper.


## 9) Errors, Logging, Alerts
- Convert technical errors → user-meaningful messages at the edge (VM/View).
- Logging: use `os.Logger` categories in a shared logger; avoid `print` in production.
- Alerts/Toasts/Sheets: expose as VM state (e.g., `@Published var alert: AlertModel?`) and render with `.alert` / `.sheet`.

## 10) App Lifecycle & Background
- Use **SwiftUI App** entry point. Handle lifecycle via `@Environment(\.scenePhase)`.
- Long operations must be cancellable/resumable; never block the main thread.

## 11) Folder Layout (View-level MVVM)
> **Rule:** Each **View** lives with its **associated ViewModel** in its **own folder**. A single **screen** can be composed of multiple such View folders.

```
App/
  Application/                      // App entry, environment, composition root
  DesignSystem/                     // Colors, fonts, spacing, modifiers
  Presentation/
    <FeatureName>/
      Views/                        // View-level MVVM folders
        <ViewName>/
          <ViewName>View.swift
          <ViewName>ViewModel.swift
          <ViewName>Models.swift        // optional UI models/intents
        <ChildViewName>/
          <ChildViewName>View.swift
          <ChildViewName>ViewModel.swift
      Screens/                      // Optional: screen containers that compose Views
        <ScreenName>/
          <ScreenName>ContainerView.swift  // orchestration/composition only
          <ScreenName>ContainerViewModel.swift (optional, only if routing/flow state is shared)
      Components/                   // Reusable SwiftUI subviews used across multiple Views
      Models/                       // Feature domain models (non-DTO)
  Data/                        // Models
  Domain/                       // All Business Logic, Layer that will directly communicate with External Dependencies in Infrastructure
  Infrastructure/                            // Outermost layer, persistance with swiftdata, networking (Apiclient) etc
```

### Naming & Conventions
- Folder name = **`<ViewName>`**. Files inside must be **`<ViewName>View.swift`** and **`<ViewName>ViewModel.swift`**.
- If a View is purely presentational and requires **no** ViewModel, keep it in its **own folder** with only the View file.
- Nested/child views: create sibling folders next to the parent (see `ChildViewName` example).
- Screen containers may exist to compose multiple Views; they **do not** replace view-level VMs.

## 12) Agent Generation Checklist
- **SwiftUI-only** for UI (no UIKit unless explicitly asked; if needed, wrap via Representables).
- **MVVM at the view level**:
  - For **each new View**, create a folder `Features/<Feature>/Views/<ViewName>/` with:
    - `<ViewName>View.swift`
    - `<ViewName>ViewModel.swift` (`@MainActor`, `ObservableObject`) — omit only if the View is presentational.
- For **screen compositions**, optionally create a container under `Features/<Feature>/Screens/<ScreenName>/` that wires child Views together. Keep shared routing/flow state here if needed.
- Before applying, **list files to add/modify** and their paths.
- Keep diffs minimal; do not touch unrelated modules.
- Use **async/await**; annotate VMs with `@MainActor` where appropriate.
- Keep files focused (prefer one primary type per file).
- Do **not** add tests, lints, localization, SwiftGen, privacy manifests, Instruments notes, accessibility, or PR templates unless explicitly requested.

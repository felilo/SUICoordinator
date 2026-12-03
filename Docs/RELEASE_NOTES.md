# Release Notes — v1.6.0

## Breaking Changes

### `TabCoordinatorType.currentPage` is now optional
`currentPage` changed from `Page` to `Page?`, so a tab coordinator can represent "no tab selected". An explicitly assigned `nil` is now preserved instead of falling back to the initial page. `getCoordinatorSelected()` throws `TabCoordinatorError.coordinatorSelected` when `currentPage` is `nil`. Custom `TabCoordinatorType` conformances and code reading `currentPage` must handle the optional.

### `setCurrentPage(_:)` signature and matching
`setCurrentPage` now takes `Page?` instead of `(any TabPage)?` and matches pages by `id` instead of `position`. Passing the page that is already current is a no-op.

## New Features

### macOS support in `RouterView`
`RouterView` now has a dedicated `NavigationStack` variant for macOS that attaches the sheet coordinator to the root and to each pushed destination, so sheets presented from pushed screens work on macOS.

## Bug Fixes

### Coordinator environment injection
`\.coordinator` is now injected on the `NavigationStack` root and on every navigation destination. Previously, screens pushed onto the stack could miss the coordinator in their environment.

### Retain cycle between sheets and coordinator
`coordinatorType` is now passed to the sheet coordinator view as a closure with a weak capture instead of a strong reference, so presented sheets no longer keep the coordinator alive.

### `topCoordinator` resolves the deepest coordinator of the selected tab
When the top coordinator is a `TabCoordinator`, the lookup now continues through `getDeepCoordinator` from the selected tab's coordinator, so it reaches the deepest active coordinator inside that tab. Applies to both `SUICoordinator` and `SUICoordinator16`.

### Sheet no longer dismissed by a transient disappear
SwiftUI can report a disappear immediately followed by an appear for sheet content that is still presented (for example a coordinator sheet presented from a split view inside a full-screen cover). That was treated as a dismissal and removed the sheet. The disappear is now deferred by one hop and dropped if the content has reappeared.

---

# Release Notes — v1.5.0

## Bug Fixes

### `pop` and `popToRoot` no longer use `Task.sleep` — replaced with event-driven wait
`pop(animated:)` and `popToRoot(animated:)` previously fell through immediately after updating the navigation stack, relying on `Task.sleep` to approximate when the pop animation had completed. They now subscribe to a `didPop` broadcast channel and resume only after `RouterView` fires the signal from `.onDisappear` — the point at which SwiftUI confirms the transition has finished. This eliminates all timing guesswork from pop sequences.

### `removeSheet(at:animated:)` no longer uses `Task.sleep` — replaced with event-driven wait
`removeSheet(at:animated:)` previously used `Task.sleep` to wait for the sheet dismissal animation. It now awaits a signal on the `SheetCoordinator.onFinish` broadcast channel, which `RouterView` fires inside `.onDisappear` once the sheet actually disappears. Dismissal sequencing is now deterministic regardless of device speed or animation duration.

### `updateItems(animated:)` delay removed
`updateItems` previously ended with an unconditional `Task.sleep(for: .milliseconds(250))` after syncing the navigation stack. This delay has been removed entirely; synchronization is now handled by the `didPop` broadcast described above.

### `SheetCoordinator.clean()` — correct boundary-group algorithm for mixed stacks
`clean()` previously used hardcoded index lookups to decide which sheets to remove, producing incorrect results when `.sheet` and `.fullScreenCover` layers were interleaved arbitrarily. It now computes removal indices using a boundary-group scan: consecutive items sharing the same presentation style are treated as one group, and only the boundary items (where style changes) are targeted for removal. This correctly handles all stack configurations without special-casing.

### `Router.restart()` no longer calls `clean()` twice
`restart()` was invoking `sheetCoordinator.clean()` twice in sequence. The duplicate call has been removed and the remaining `popToRoot` + `clean()` calls now run concurrently with `async let`, reducing restart time.

## Improvements

### Internal `Router` members hidden behind `RouterInternalType`
All internal-only router requirements (`sheetCoordinator`, `itemManager`, `sheetDidDismiss`, `didPop`, `addSheetItem`, etc.) have been moved from `RouterType` to a new internal protocol `RouterInternalType`. The public `RouterType` protocol now exposes only the navigation API that library consumers are intended to use. This change has no impact on existing coordinator code — the `Router` class conforms to both protocols.

### Default-parameter overloads added to `RouterType`
`navigate(to:)`, `pop()`, `popToRoot()`, `dismiss()`, `close()`, and `finishFlow()` now have default-parameter overloads on `RouterType`. Call sites that previously had to pass `animated: true` explicitly can now omit the parameter.

### Internal router accessors renamed to `anyRouter` / `internalRouter`
The coordinator internal accessors previously named `root` / `rootInternal` have been renamed to `anyRouter` / `internalRouter`. These are implementation details not part of the public API; the rename makes their purpose clearer in coordinator source.

---

# Release Notes — v1.4.3

## New Features

### Primary associated types on `CoordinatorType` and `TabCoordinatorType`
`CoordinatorType` and `TabCoordinatorType` now declare primary associated types (`CoordinatorType<Route>`, `TabCoordinatorType<Page>`). This removes the need for the `any` keyword when referencing these protocols in generic constraints and `some` return positions, resulting in cleaner, more expressive API call sites.

### Full Swift 6 compliance
All library targets (`SUICoordinator`, `SUICoordinator16`, `SUICoordinatorCore`, `SUICoordinatorMacros`) and test targets now compile cleanly under Swift 6 strict concurrency. The swift-tools-version has been bumped to `6.0`.

## Improvements

### `@Coordinator` macro updated for new type constraints
The `@Coordinator` macro has been updated to align with the primary associated type changes on `RouterType` and `CoordinatorType`, ensuring generated code remains compatible with Swift 6 strict concurrency checks.

---

# Release Notes — v1.4.2

## New Features

### `Coordinator<Route>` subclassing as an alternative to `@Coordinator` macro
The `Coordinator<Route>` base class is now fully usable without the macro. Subclass it directly when you prefer explicit inheritance over the macro syntax:

```swift
class HomeCoordinator: Coordinator<HomeRoute> {
    override func start() async {
        await startFlow(route: .home)
    }
}
```

### `RouteType` typealias added to `SUICoordinator16`
`RouteType` is now re-exported from `SUICoordinator16`, matching the `SUICoordinator` public API surface and removing the need to reference `SUICoordinatorCore` directly.

## Improvements

### `TabCoordinator` badges use `PassthroughSubject` instead of `AsyncStream`
The `badges` property in `TabCoordinatorType` and `TabCoordinator` has been changed from `AsyncStream<(String?, Page)>` to `PassthroughSubject<(String?, Page), Never>`. This makes badge updates easier to drive imperatively and removes the need to manage a stream continuation. These changes was implemented only in SUICoordinator16

### `TabCoordinatorType` gains primary associated type and mutable `viewContainer`
`TabCoordinatorType` now uses primary associated type syntax (`TabCoordinatorType<Page>`), and the `viewContainer` requirement is now `get`/`set` instead of get-only, enabling assignment after initialisation. These changes was implemented only in SUICoordinator16

### `Coordinator.uuid` is now eagerly initialised
`uuid` is now set to `UUID().uuidString` as an inline default, removing the lazy guard that previously populated it inside `start()`. The `uuid` is stable from the moment the coordinator is allocated.

### `TabCoordinator` and `TabCoordinatorType` documented
Public API documentation comments have been added to `TabCoordinator` and `TabCoordinatorType`, covering all properties and methods.

---

# Release Notes — v1.3.2

## Bug Fixes

### `Router.finishFlow` no longer uses arbitrary `sleep` — replaced with event-driven wait
`finishFlow(animated:)` previously waited for sheet dismissal using a fixed `Task.sleep` (500ms animated, 100ms unanimated). This was fragile and caused timing issues under load. The router now uses an `AsyncBroadcast<Void>` channel (`onFinish`). The `RouterView`'s `onDisappear` callback fires `onFinish.send(())` when the sheet actually disappears, and `finishFlow` awaits that signal before continuing. This removes all guesswork from the dismiss-then-finish sequence.

### Spurious 0.2s delay removed before child coordinator `finish`
`CoordinatorType+Helpers` had a `Task.sleep(for: .seconds(0.2))` inside the `onRemoveItem` closure before calling `coordinator.finish(animated:)`. This delay was not necessary and has been removed.

### `RouterView` no longer re-reads `coordinator.router` in closures — uses captured `viewModel`
`addSheetTo(view:)` and `navigationStack(rootView:)` now capture `viewModel` (the coordinator's router, already held as a property) instead of accessing `coordinator.router` on each call. This eliminates a subtle re-capture issue that could cause the closures to reference a stale router after coordinator teardown.

### `ViewDidLoadModifier` switched from `.task` to `.onAppear`
The `viewDidLoad` trigger used `.task { }`, which runs asynchronously and can fire slightly after the view appears. Switching to `.onAppear` ensures the `viewDidLoad` action fires synchronously with the appearance event, matching the expected semantics.

### `CustomTransitionView.finish()` no longer manually calls `onDismiss`
The `finish()` function previously set `showContent = false`, slept for 0.3 s, and then called `onDismiss?("")`. Dismiss callbacks are now handled via `.onDisappear` on the sheet content in `SheetCoordinatorView`, so the manual sleep and `onDismiss` call inside `finish()` have been removed to avoid double-firing.

### Orphaned custom sheets cleaned up when a sheet below them is dismissed
When a native sheet (`.sheet`, `.fullScreenCover`, `.detents`) was dismissed — either programmatically or by swipe — any `.custom` transition sheets stacked above it were left orphaned because SwiftUI has no binding to nil out for them. `SheetCoordinator.remove(at:)` now calls `removeCustomSheets(at:)` before processing the removal, which finds and removes all custom-transition items above the dismissed index.

### `isCoordinator` flag added to `SheetItemType` and tracked by `SheetCoordinator`
A new `isCoordinator: Bool` property has been added to the `SheetItemType` protocol and `SheetItem`. `SheetCoordinator` tracks this flag and exposes it as `isCoordinator: Bool`. `RouterView` uses it to route `onDismiss` and `onDisappear` callbacks correctly — only coordinator-backed sheets await the `onFinish` signal; plain route sheets are removed immediately on dismiss.

### `SheetCoordinator` fires `onRemoveItem` for coordinator items above a removed sheet
When a sheet at a given index is removed, `handleRemove` now scans all items above it and fires `onRemoveItem` for any that are coordinator-backed, ensuring coordinator lifecycle callbacks are not silently dropped when a parent sheet is dismissed out of order.

### Custom presentation style `fullScreen` flag is now preserved
`CoordinatorType+Helpers` previously forced `fullScreen: true` on all `.custom` presentation styles when presenting a coordinator. It now preserves the `fullScreen` value already set on the style, and sets push-converted custom styles to `fullScreen: false`.

### `clearModalBackground` restored in `RouterView` for tab coordinators
The `.clearModalBackground` modifier was accidentally dropped from `RouterView` in a prior change. It has been restored — it is applied only when `coordinator.isTabCoordinable` is `true`, preserving correct background clearing behaviour for tab-embedded coordinators.

## Improvements

### Push navigation uses spring animation
Routes presented with `.push` now use `.spring(response: 0.35, dampingFraction: 0.85)` instead of `.default`, giving push transitions a natural feel consistent with `NavigationStack` behaviour.

### `onDisappear` callback added to `SheetCoordinatorView` and `View+Modifiers`
A new `onDisappear: ActionClosure?` parameter has been added to `SheetCoordinatorView` and the `.sheetCoordinator(...)` view modifier. It is invoked when the sheet content view disappears, enabling reliable post-dismissal callbacks without polling or timers.

### `SheetCoordinator.clean()` sleep reduced from 100ms to 50ms
The `Task.sleep` in `clean()` between `removeSheet` and `removeAll` has been reduced from 100ms to 50ms, making coordinator teardown faster while still allowing the removal animation to complete.

### `Router.updateItems(animated:)` delay is conditional
`updateItems` now accepts an `animated: Bool` parameter. A 150ms delay is applied only when `animated` is `true`, so unanimated resets (e.g. `popToRoot(animated: false)`) return immediately.

---

# Release Notes — v1.3.1

## Bug Fixes

### Memory leak in `RouterView` — `Router` no longer owned by the view
`RouterView` previously held its own `@State var viewModel: Router<...>`, creating an independent router instance that was separate from the coordinator's router. This caused the router to be retained by the view even after the coordinator finished, leading to a memory leak. `RouterView` now reads the router directly from its coordinator, ensuring the router's lifetime is tied to the coordinator.

### Coordinator environment not propagated through sheet presentations
The coordinator was not available via `@Environment(\.coordinator)` (or `@EnvironmentObject` on iOS 16) inside views presented as sheet, fullScreenCover, or detents. `.environment(\.coordinator, coordinator)` is now applied after the `sheetCoordinator` modifier in `RouterView`, so all presented views receive the coordinator correctly.

### `SheetCoordinator.clean()` left observable `items` out of sync
After `clean()` cleared the internal `ItemManager`, it did not call `updateItems()`, leaving the observable `items` array with stale entries. Views and tests observing `sheetCoordinator.items` would see incorrect counts. `clean()` now calls `updateItems()` after clearing state.

### `Router.clean()` and `Router.restart()` reset sheet coordinator to a fresh instance
`clean()` and `restart()` now replace the `sheetCoordinator` with a new instance instead of calling `clean()` on the existing one, ensuring a fully reset state with no residual entries.

### `@Coordinator` macro applied `@ObservationTracked` to `@ObservationIgnored` vars
The `MemberAttributeMacro` role of `@Coordinator` unconditionally applied `@ObservationTracked` to all stored `var` properties, including those already annotated with `@ObservationIgnored`. This caused a compiler error when both attributes were present. The macro now skips `@ObservationTracked` when `@ObservationIgnored` is already on the property.

## Improvements

### Shared coordinator environment key
A shared `\.coordinator` environment key (`EnvironmentValues.coordinator: (any CoordinatorType)?`) has been added to both `SUICoordinator` and `SUICoordinator16`. Views can now access their coordinator without importing a specific coordinator type:

```swift
// iOS 17
@Environment(\.coordinator) private var coordinator

// iOS 16
@Environment(\.coordinator) private var coordinator
```

### `Router.setView(with:)` added to `RouterType`
`setView(with:)` is now part of the `RouterType` protocol, making it accessible anywhere a `RouterType` is used.

---

# Release Notes — v1.1.1

## Improvements

### `@Coordinator` macro — custom `init` now supported
Previously, coordinators using the `@Coordinator` macro could not define a custom `init` with parameters because the macro always generated a fixed `@MainActor public init()` that owned the `router` assignment. `Router.init()` is now `nonisolated` and `router` is initialized inline as a stored-property default, freeing the generated `init` from `@MainActor` and allowing user-written initializers to coexist without any actor annotation.

```swift
// Before — custom init was not possible; only the macro-generated init() could be used
@Coordinator(HomeRoute.self)
class HomeCoordinator {
    // ❌ could not add custom init with parameters
}

// After — custom init works with no boilerplate
@Coordinator(HomeRoute.self)
class HomeCoordinator {
    @ObservationIgnored private let animated: Bool

    init(animated: Bool = true) {
        self.animated = animated
    }
}
```

### `Router.init()` is now `nonisolated`
`Router.init()` no longer requires a `@MainActor` context, making it safe to call as a stored-property inline default and from `nonisolated` init sites.

---

# Release Notes — v1.0.1

## New Features

### `SUICoordinator16` — iOS 16 Support
A new `SUICoordinator16` target mirrors the full `SUICoordinator` API using `ObservableObject` + Combine, allowing the same coordinator pattern on iOS 16+ deployments.

- Views inject coordinators via `.environmentObject()` / `@EnvironmentObject`
- All coordinator, router, sheet, and tab types use `@Published` for reactive properties
- Identical public API surface to `SUICoordinator` — switch targets, not code patterns

### `SUICoordinatorCore` — Shared Foundation
A new `SUICoordinatorCore` target extracts platform-agnostic types (routes, sheet items, actors, view helpers) into a dependency-free module shared by both platform layers. Both `SUICoordinator` and `SUICoordinator16` re-export it automatically — no additional import needed.

### `@Coordinator` Macro (iOS 17+)
A new `@Coordinator(Route.self)` Swift macro eliminates boilerplate for coordinator classes. Instead of subclassing `Coordinator<Route>`, annotate a plain class:

```swift
@Coordinator(HomeRoute.self)
class HomeCoordinator {
    func start() async {
        await startFlow(route: .home)
    }
}
```

The macro generates `router`, `uuid`, `parent`, `children`, `tagId`, and `init()` automatically, and conforms the class to `CoordinatorType`.

### `getCoordinatorPresented()`
New function on `CoordinatorType` that traverses the active coordinator hierarchy and returns the currently visible coordinator. Useful for deep linking and analytics.

```swift
let active = try rootCoordinator.getCoordinatorPresented()
```

### Navigation Helper `navigate(toRoute:)`
New convenience method on `CoordinatorType` that wraps the route-based navigation call, reducing the amount of code needed in coordinator subclasses.

---

## Improvements

- **`@Observable` migration** — `SUICoordinator` (iOS 17+) now uses the `@Observable` macro throughout. `CoordinatorView` uses `@State`, `RouterView` uses `.environment()`, and `SheetCoordinatorView` uses `@Bindable`. This removes the Combine dependency from the iOS 17 target entirely.
- **`@MainActor` isolation pushed to type level** — `Router`, `SheetCoordinator`, `RouterType`, `CoordinatorType`, and `TabCoordinatorType` now declare `@MainActor` at the class/protocol level. Per-method annotations have been removed.
- **Tab coordinator deduplication** — `TabCoordinator` now prevents the same child coordinator from being appended more than once.
- **`close()` helper** — New `close()` function on `CoordinatorType` simplifies dismissing the current coordinator without manually calling `finishFlow`.
- **Expanded test suite** — ~111 unit tests across all public APIs, including new files: `ItemManagerTests`, `SheetItemTests`, `TransitionPresentationStyleTests`, and expanded `CoordinatorTests`, `RouterTests`, and `TabCoordinatorTests`.

## Breaking Changes

- **`start(animated:)` → `start()`** — The `animated` parameter has been removed from `start()`. Animation is now handled per-navigation call.
- **`finishFlow` parameter removed from `close()`** — `close()` no longer accepts a `finishFlow` flag. Use `finishFlow(animated:)` directly when needed.
- **`popToView` removed** — The `popToView` navigation method has been removed. Use `popToRoot()` combined with targeted `navigate` calls instead.
- **`isTabCoordinable` removed from `Router`** — This internal property has been removed from the public API.
- **`SUICoordinator` now requires iOS 17** — The `SUICoordinator` target carries `@available(iOS 17.0, *)` throughout. Use `SUICoordinator16` for iOS 16 support.

---

## Migration Guide

### Switching from `SUICoordinator` (pre-1.0.1) on iOS 16

Replace the SPM dependency product:

```swift
// Before
.product(name: "SUICoordinator", package: "SUICoordinator")

// After (iOS 16+)
.product(name: "SUICoordinator16", package: "SUICoordinator")
```

Update view coordinator access:

```swift
// Before
@EnvironmentObject var coordinator: HomeCoordinator

// After (iOS 17, SUICoordinator)
@Environment(HomeCoordinator.self) var coordinator

// After (iOS 16, SUICoordinator16)
@EnvironmentObject var coordinator: HomeCoordinator  // unchanged
```

### Removing `animated` from `start()`

```swift
// Before
override func start() async {
    await startFlow(route: .home, animated: true)
}

// After
override func start() async {
    await startFlow(route: .home)
}
```

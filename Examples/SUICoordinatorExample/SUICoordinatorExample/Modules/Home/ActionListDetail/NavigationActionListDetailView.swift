//
//  NavigationActionListDetailView.swift
//
//  Copyright (c) Andres F. Lozano
//
//  Permission is hereby granted, free of charge, to any person obtaining a copy
//  of this software and associated documentation files (the "Software"), to deal
//  in the Software without restriction, including without limitation the rights
//  to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
//  copies of the Software, and to permit persons to whom the Software is
//  furnished to do so, subject to the following conditions:
//
//  The above copyright notice and this permission notice shall be included in
//  all copies or substantial portions of the Software.
//
//  THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
//  IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
//  FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
//  AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
//  LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
//  OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN
//  THE SOFTWARE.
//

import SwiftUI

/// Detail screen of the Home flow, showing a list of actions that exercise the coordinator's
/// navigation API (push, sheet, fullscreen, detents, custom presentation, close, restart, finish).
///
/// ## Architecture: MVVM
/// This screen follows the **MVVM** (Model–View–ViewModel) pattern:
/// - **View** (`NavigationActionListDetailView`): purely declarative UI. It renders state and
///   forwards user taps to the view model; it contains no navigation logic and never talks to
///   the coordinator directly.
/// - **ViewModel** (`NavigationActionListDetailViewModel`): an `@MainActor @Observable` class
///   that owns the screen state (`title`, `counter`) and exposes one `async` method per action.
///   Each method delegates to the `HomeCoordinator`, which is the only place that decides *how*
///   to navigate.
/// - **Coordinator** (`HomeCoordinator`): injected into the view model, keeping navigation
///   concerns out of the view layer.
///
/// The view owns its view model through `@State`, so the view model keeps its identity (and
/// its running `counter`) across view re-evaluations. SwiftUI's Observation framework refreshes
/// the view whenever a property it reads from the view model changes.
///
/// ## Environment
/// When hosted inside a `CustomTabView`, the view also reads `\.setCustomTabBadge` to update
/// tab badges; this is a UI-only concern, so it stays in the view.
///
/// - Parameters (init):
///   - coordinator: The `HomeCoordinator` handed to the view model to perform navigation.
///   - title: Text shown as the navigation title.
struct NavigationActionListDetailView: View {
    /// The screen's view model (MVVM). Owned via `@State` so it survives view re-evaluations
    /// and keeps the running `counter`.
    @State private var viewModel: NavigationActionListDetailViewModel

    /// Random background color, generated once per view instance to make each pushed screen
    /// visually distinguishable in the navigation stack.
    private let backgroundColor: Color = Self.makeRandomColor()
    
    /// Badge setter injected by `CustomTabView` via `\.setCustomTabBadge`.
    ///
    /// `nil` when this view is not inside a `CustomTabView` tab bar.
    /// Call it with a `(value: String?, page: MyTabPage)` tuple to update a tab badge:
    /// ```swift
    /// setCustomTabBadge?(("5", .first))  // shows "5" on the .first tab
    /// ```
    @Environment(\.setCustomTabBadge) var setCustomTabBadge

    /// Creates the view and its view model.
    ///
    /// - Parameters:
    ///   - coordinator: The `HomeCoordinator` the view model delegates navigation to.
    ///   - title: Text shown as the navigation title.
    init(coordinator: HomeCoordinator, title: String) {
        self._viewModel = .init(wrappedValue: .init(
            coordinator: coordinator,
            title: title
        ))
    }
    
    /// A colored background with a list of action rows. Each row calls a view model method;
    /// the toolbar shows the view model's live `counter`.
    var body: some View {
        ZStack {
            backgroundColor.ignoresSafeArea()
            
            List {
                ActionRow(title: "Navigate To PushView") {
                    setCustomTabBadge?(("5", .first))
                    await viewModel.navigateToPushView()
                }
                ActionRow(title: "Presents SheetView") { await viewModel.presentSheet() }
                ActionRow(title: "Presents FullscreenView") { await viewModel.presentFullscreen() }
                ActionRow(title: "Presents DetentsView") { await viewModel.presentDetentsView() }
                ActionRow(title: "Presents View With Custom Presentation") { await viewModel.presentViewWithCustomPresentation() }
                ActionRow(title: "Restart Coordinator") { await viewModel.restartCoordinator() }
                ActionRow(title: "Close View") { await viewModel.close() }
                ActionRow(title: "Finish Coordinator") { await viewModel.finish() }
            }
            .scrollContentBackground(.hidden)
            .navigationTitle("\(viewModel.title)")
            .toolbar { ToolbarItemGroup {
                Text("Counter: \(viewModel.counter)")
            }}
        }
    }
    
    /// Returns a color with random red, green and blue components.
    private static func makeRandomColor() -> Color {
        let red = Double.random(in: 0...1)
        let green = Double.random(in: 0...1)
        let blue = Double.random(in: 0...1)
        return Color(red: red, green: green, blue: blue)
    }
}


#Preview {
    NavigationActionListDetailView(coordinator: .init(), title: "Preview")
}

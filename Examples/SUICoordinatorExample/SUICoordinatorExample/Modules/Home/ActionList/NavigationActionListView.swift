//
//  ActionListView.swift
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

/// Root screen of the Home flow, listing actions that exercise the coordinator's navigation API
/// (push, sheet, fullscreen, detents, custom presentation, tab coordinator and finish).
///
/// ## Architecture
/// Unlike `NavigationActionListDetailView`, this screen has no view model. It reads the current
/// coordinator from the environment (`\.coordinator`) and casts it to `ActionListCoordinatorType`,
/// so the view depends only on the navigation actions it needs rather than on a concrete coordinator.
struct NavigationActionListView: View {

    /// The type-erased coordinator injected by SUICoordinator through `\.coordinator`.
    @Environment(\.coordinator) var anyCoordinator

    /// Badge setter injected by `DefaultTabView` via `\.setTabBadge`.
    ///
    /// `nil` when this view is not inside a `DefaultTabView` tab bar.
    /// Call it with a `(value: String?, page: MyTabPage)` tuple to update a tab badge:
    /// ```swift
    /// setTabBadge?(("10", .first))  // shows "10" on the .first tab
    /// ```
    @Environment(\.setTabBadge) private var setTabBadge
    
    /// `anyCoordinator` viewed as `ActionListCoordinatorType`.
    ///
    /// `nil` when the injected coordinator does not conform, in which case taps do nothing.
    private var coordinator: ActionListCoordinatorType? {
        anyCoordinator as? ActionListCoordinatorType
    }

    /// A gray background with a list of action rows, each forwarding to the coordinator, grouped
    /// into a "Navigation" section (push, sheet, fullscreen, detents, custom presentation) and a
    /// "Coordinators" section (tab coordinator). The toolbar's "Finish flow" button finishes the
    /// coordinator.
    var body: some View {
        ZStack {
            Color.gray.ignoresSafeArea()
            
            List {
                Section {
                    ActionRow(title: "Push NavigationView", systemImage: "arrow.forward.square.fill") {
                        setTabBadge?(("10", .first))
                        await coordinator?.navigateToPushView()
                    }
                    .accessibilityIdentifier("btn_pushNavigationView")

                    ActionRow(title: "Presents SheetView", systemImage: "rectangle.bottomthird.inset.fill") {
                        await coordinator?.presentSheet()
                    }
                    .accessibilityIdentifier("btn_presentsSheetView")

                    ActionRow(title: "Presents FullscreenView", systemImage: "rectangle.fill.on.rectangle.fill") {
                        await coordinator?.presentFullscreen()
                    }

                    ActionRow(title: "Presents DetentsView", systemImage: "rectangle.split.2x1.fill") {
                        await coordinator?.presentDetents()
                    }

                    ActionRow(title: "Present with Custom Presentation", systemImage: "sparkles.rectangle.stack.fill") {
                        await coordinator?.presentViewWithCustomPresentation()
                    }
                } header: {
                    ActionSectionHeader(
                        title: "Navigation",
                        description: "The library is open to any kind of navigation or presentation: push, sheet, fullscreen, detents, hero transitions or your own custom style. These examples show only some of them."
                    )
                }

                Section {
                    ActionRow(title: "Presents Tab view Coordinator", systemImage: "square.grid.2x2.fill") {
                        await coordinator?.presentCustomTabCoordinator()
                    }
                } header: {
                    ActionSectionHeader(
                        title: "Coordinators",
                        description: "A whole flow can be encapsulated in its own coordinator and presented from any view, with any presentation kind, built-in or custom. Here a tab coordinator is presented, but any container UI works."
                    )
                }
            }
            .scrollContentBackground(.hidden)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button {
                        Task { await coordinator?.finish() }
                    } label: {
                        Text("Finish flow")
                            .font(.headline)
                    }
                }
            }
            .navigationTitle("Navigation Action List")
        }
    }
}

#Preview {
    NavigationActionListView()
}

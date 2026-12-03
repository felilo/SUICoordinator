//
//  TabbarActionListView.swift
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
import SUICoordinator

/// Root screen of the Navigation Hub flow, listing actions that present the example app's other
/// coordinators (default tab, custom tab, split view, home and navigation action list).
///
/// ## Architecture
/// Like `NavigationActionListView`, this screen has no view model. It reads the current
/// coordinator from the environment (`\.coordinator`) and casts it to `NavigationHubCoordinatorType`,
/// so the view depends only on the navigation actions it needs rather than on a concrete coordinator.
struct CoordinatorActionListView: View {

    /// Whether this view is currently presented modally, injected by SUICoordinator.
    @Environment(\.isPresented) private var isPresented

    /// The type-erased coordinator injected by SUICoordinator through `\.coordinator`.
    @Environment(\.coordinator) var anyCoordinator

    /// `anyCoordinator` viewed as `NavigationHubCoordinatorType`.
    ///
    /// `nil` when the injected coordinator does not conform, in which case taps do nothing.
    private var coordinator: NavigationHubCoordinatorType? {
        anyCoordinator as? NavigationHubCoordinatorType
    }

    /// A gray background with action rows grouped into a "Presentation styles" section (detents and
    /// push, two of the many styles the library supports) and a "Tabs and split views" section
    /// (default tab, custom tab and split view coordinators). Each row forwards to the coordinator.
    /// The toolbar's "Finish flow" button finishes the coordinator.
    var body: some View {
        ZStack {
            
            Color.gray.ignoresSafeArea()
            
            List {
                Section {
                    ActionRow(title: "Presents Home Coordinator", systemImage: "rectangle.bottomthird.inset.fill") {
                        await coordinator?.presentHomeCoordinator()
                    }

                    ActionRow(title: "Presents Coordinator with push navigation", systemImage: "rectangle.bottomthird.inset.fill") {
                        await coordinator?.presentHomeCoordinatorWithCustomNavigation()
                    }

                    ActionRow(title: "Presents Navigation Action List", systemImage: "list.bullet.rectangle.fill") {
                        await coordinator?.presentNavigationActionList()
                    }
                } header: {
                    ActionSectionHeader(
                        title: "Presentation styles",
                        description: "A coordinator flow is open to any kind of presentation: push, sheet, detents, fullscreen, hero transitions or your own custom style. These examples show only detents and push."
                    )
                }

                Section {
                    ActionRow(title: "Presents Default Tab Coordinator", systemImage: "rectangle.fill.on.rectangle.fill") {
                        await coordinator?.presentDefaultTabCoordinator()
                    }

                    ActionRow(title: "Presents Custom Tab Coordinator", systemImage: "square.grid.2x2.fill") {
                        await coordinator?.presentCustomTabCoordinator()
                    }

                    ActionRow(title: "Presents Split View Coordinator", systemImage: "sidebar.left") {
                        await coordinator?.presentSplitViewCoordinator()
                    }
                } header: {
                    ActionSectionHeader(
                        title: "Tabs and split views",
                        description: "Coordinators work with any container UI, such as a default TabView, a custom tab bar or a split view, and each flow keeps managing its own navigation. These examples are presented fullscreen and as a sheet, but any presentation kind works."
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
            .navigationTitle("Coordinators List")
        }
    }
}

#Preview {
    CoordinatorActionListView()
        .environment(NavigationHubCoordinator())
}

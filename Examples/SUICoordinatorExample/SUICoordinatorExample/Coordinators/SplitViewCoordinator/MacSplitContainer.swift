//
//  MacSplitContainer.swift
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

#if os(macOS)
import SwiftUI
import SUICoordinator

/// A macOS split layout: a sidebar `List` next to a `ZStack` of every page.
///
/// On macOS none of the system sidebar containers keeps the pages' navigation stacks (known
/// SwiftUI behavior): `NavigationSplitView` resets the detail's stack or merges the stacks into
/// one column, and `TabView` with `.sidebarAdaptable` destroys a tab's pushed screens. Here every
/// page's coordinator view stays in the hierarchy and only the selected one is visible and
/// hit-testable, so each page keeps its own stack and the state of its pushed screens, like a
/// default `TabView` does.
///
/// A hidden page would still add its toolbar items to the presenting window or sheet, so each
/// page is told whether it is the active one (`isPageActive`). Screens declare their toolbar with
/// `pageToolbar`, which shows the items only while the page is active.
struct MacSplitContainer: View {

    // ---------------------------------------------------------------------
    // MARK: Typealiases
    // ---------------------------------------------------------------------

    typealias DataSource = TabCoordinator<SplitViewTabPage>
    typealias Page = DataSource.Page

    // ---------------------------------------------------------------------
    // MARK: Properties
    // ---------------------------------------------------------------------

    /// The coordinator that owns pages, selection state, and child coordinator routing.
    @State var dataSource: DataSource

    // ---------------------------------------------------------------------
    // MARK: Init
    // ---------------------------------------------------------------------

    init(dataSource: DataSource) {
        self.dataSource = dataSource
    }

    // ---------------------------------------------------------------------
    // MARK: View
    // ---------------------------------------------------------------------

    var body: some View {
        HStack(spacing: 0) {
            List(selection: $dataSource.currentPage) {
                ForEach(dataSource.pages, id: \.id) { page in
                    Label(title: { page.dataSource.title }, icon: { page.dataSource.icon })
                        .tag(page)
                }
            }
            .listStyle(.sidebar)
            .frame(minWidth: 100, idealWidth: 100, maxWidth: 200)

            Divider()

            ZStack {
                ForEach(dataSource.pages, id: \.id) { page in
                    if let coordinator = dataSource.getCoordinator(with: page) {
                        let isSelected = dataSource.currentPage?.id == page.id
                        coordinator.viewAsAnyView()
                            .environment(\.isPageActive, isSelected)
                            .opacity(isSelected ? 1 : 0)
                            .allowsHitTesting(isSelected)
                            .accessibilityHidden(!isSelected)
                    }
                }

                if dataSource.currentPage == nil {
                    ContentUnavailableView("Select a section", systemImage: "sidebar.left")
                }
            }
            .frame(minWidth: 300, maxHeight: 400)
        }
        .presentationSizing(.page)
    }
}
#endif

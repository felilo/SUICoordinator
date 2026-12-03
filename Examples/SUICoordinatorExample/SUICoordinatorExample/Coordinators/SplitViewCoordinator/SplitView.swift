//
//  SplitView.swift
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

struct SplitView: View {
    
    // ---------------------------------------------------------------------
    // MARK: Typealiases
    // ---------------------------------------------------------------------
    
    typealias Page = DataSource.Page
    
    /// Concrete coordinator type this view is bound to.
    typealias DataSource = TabCoordinator<SplitViewTabPage>
    
    /// The data source that provides tab coordinator functionality.
    ///
    /// This object manages the pages, current page selection, and badge updates.
    @State var dataSource: DataSource
    
    /// Initializes a new tab view coordinator.
    ///
    /// - Parameters:
    ///   - dataSource: The tab coordinator that provides the data and coordination logic.
    init(dataSource: DataSource) {
        self.dataSource = dataSource
    }
    
    // ---------------------------------------------------------------------
    // MARK: View
    // ---------------------------------------------------------------------
    
    var body: some View {
        Group {
            if #available(iOS 18, *) {
                if #available(iOS 27, *) {
                    modernTabContainerView()
                        .defaultTabBarPlacement(.sidebar)
                }else {
                    modernTabContainerView()
                }
            } else {
                legacyTabContainerView()
            }
        }
    }
    
    // ---------------------------------------------------------------------
    // MARK: Helper funcs
    // ---------------------------------------------------------------------
    
    /// Renders the tab interface using the pre-iOS 18 `.tabItem` API.
    @ViewBuilder
    private func legacyTabContainerView() -> some View {
        TabView(selection: $dataSource.currentPage){
            ForEach(dataSource.pages, id: \.id) { page in
                dataSource.getCoordinator(with: page)?.viewAsAnyView()
                    .tabItem { buildLabelTab(with: page) }
                    .tag(page)
            }
        }
    }
    
    /// Renders the tab interface using the iOS 18+ `Tab` API.
    @available(iOS 18, *)
    @ViewBuilder
    private func modernTabContainerView() -> some View {
        TabView(selection: $dataSource.currentPage) {
            ForEach(dataSource.pages, id: \.id) { page in
                if let coordinator = dataSource.getCoordinator(with: page) {
                    Tab(value: page, role: nil) {
                        coordinator.viewAsAnyView()
                    } label: {
                        buildLabelTab(with: page)
                    }
                    .customizationID(page.id)
                }
            }
        }
        .tabViewStyle(.sidebarAdaptable)
        .presentationSizing(.page)
    }
    
    /// Builds the `Label` used for both the legacy `.tabItem` and the iOS 18 `Tab` label closure.
    ///
    /// Delegates to `page.dataSource` for the title and icon views, keeping the tab-item
    /// rendering logic in one place regardless of which API branch is active.
    private func buildLabelTab(with page: Page) -> some View {
        Label(title: { page.dataSource.title }, icon: { page.dataSource.icon } )
    }
    
    /// A weak-capturing closure forwarded to the coordinator's `setBadge(for:with:)`.
    ///
    /// Captured weakly so the view does not extend the coordinator's lifetime.
    /// This closure is injected into the environment via `\.setTabBadge` and consumed
    /// by child views that need to trigger a badge update (e.g. `NavigationActionListView`).
    private var badgeSetter: (DataSource.BadgeItem) -> Void {
        { [weak dataSource] item in
            dataSource?.setBadge(for: item.page, with: item.value)
        }
    }
}

#Preview {
    SplitView(dataSource: SplitViewCoordinator(currentPage: .hub))
        .frame(width: 600, height: 400)
}

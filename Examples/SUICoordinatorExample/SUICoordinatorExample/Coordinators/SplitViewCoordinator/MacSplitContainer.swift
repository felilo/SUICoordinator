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

/// A macOS split layout: a sidebar `List` next to the selected page.
///
/// On macOS the system sidebar containers lose a page's navigation stack: `NavigationSplitView`
/// resets the detail's stack, and `TabView` with `.sidebarAdaptable` destroys a tab's pushed
/// screens. Here only the selected page is attached, so its stack and its toolbar are the real
/// ones. The pages' navigation paths live in their routers, so they survive switching pages. State
/// that a screen needs to keep must live outside the view (for example in a view model owned by
/// the coordinator), because a page's views are recreated when it is selected again.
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
        MacSplitLayout {
            List(selection: $dataSource.currentPage) {
                ForEach(dataSource.pages, id: \.id) { page in
                    Label(title: { page.dataSource.title }, icon: { page.dataSource.icon })
                        .tag(page)
                }
            }
        } detail: {
            ZStack {
                ForEach(dataSource.pages, id: \.id) { page in
                    if dataSource.currentPage?.id == page.id,
                       let coordinator = dataSource.getCoordinator(with: page) {
                        coordinator.viewAsAnyView()
                    }
                }

                if dataSource.currentPage == nil {
                    ContentUnavailableView("Select a section", systemImage: "sidebar.left")
                }
            }
        }
        .presentationSizing(.page)
    }
}

/// The chrome of the split layout: a sidebar next to a detail area. Kept separate from the
/// coordinator so its look can be previewed without waiting for the coordinators to start.
private struct MacSplitLayout<Sidebar: View, Detail: View>: View {

    /// Width of the sidebar.
    static var sidebarWidth: CGFloat { 200 }

    let sidebar: Sidebar
    let detail: Detail

    init(@ViewBuilder sidebar: () -> Sidebar, @ViewBuilder detail: () -> Detail) {
        self.sidebar = sidebar()
        self.detail = detail()
    }

    var body: some View {
        HStack(spacing: 0) {
            sidebar
                .listStyle(.sidebar)
                .frame(width: Self.sidebarWidth)

            Divider()

            // Like a split view's detail column, the page's background runs under the toolbar while its
            // content stays below it: the top safe area is ignored, then given back as padding.
            detail
                .toolbarBackgroundVisibility(.hidden, for: .windowToolbar)
        }
    }
}

#Preview {
    MacSplitContainer(dataSource: SplitViewCoordinator(currentPage: .hub))
        .frame(width: 600, height: 400)
}


#Preview {
    // The coordinator pushes a screen in Home after 0.3 seconds, so the toolbar shows the back button.
    MacSplitContainer(dataSource: SplitViewCoordinator())
        .frame(width: 900, height: 450)
}

/// A pushed screen with toolbar items inside the layout, available immediately (no coordinators),
/// to check how the navigation bar looks.
#Preview("Layout with a pushed screen") {
    MacSplitLayout {
        List(selection: .constant("Home")) {
            Label("Home", systemImage: "house.fill").tag("Home")
            Label("Hub", systemImage: "network").tag("Hub")
        }
    } detail: {
        NavigationStack(path: .constant([1])) {
            Color.clear
                .navigationDestination(for: Int.self) { _ in
                    ZStack {
                        Color.indigo.opacity(0.6).ignoresSafeArea()
                        List {
                            ForEach(["Navigate To PushView", "Presents SheetView", "Close View"], id: \.self) {
                                Text($0).padding(8)
                            }
                        }
                        .scrollContentBackground(.hidden)
                    }
                    .navigationTitle("Hello, PushView! 1")
                    .toolbar { ToolbarItemGroup { Text("Counter: 6") } }
                }
        }
    }
    .frame(width: 900, height: 450)
}
#endif

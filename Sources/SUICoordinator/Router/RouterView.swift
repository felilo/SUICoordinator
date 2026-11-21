//
//  RouterView.swift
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

@available(iOS 17.0, *)
struct RouterView<C: CoordinatorType>: View {
    
    // --------------------------------------------------------------------
    // MARK: Properties
    // --------------------------------------------------------------------
    
    private var coordinator: C
    private var viewModel: AnyRouterInternalType<C.Route>? { coordinator.router as? AnyRouterInternalType<C.Route> }
    @State private var popOccurred = false
    @State private var hasStackAppeared = false

    // --------------------------------------------------------------------
    // MARK: Constructor
    // --------------------------------------------------------------------
    
    public init(coordinator: C) {
        self.coordinator = coordinator
    }
    
    // --------------------------------------------------------------------
    // MARK: View
    // --------------------------------------------------------------------
    
    var body: some View {
        ZStack { buildBody() }
    }
    
    // --------------------------------------------------------------------
    // MARK: View helper functions
    // --------------------------------------------------------------------
    
    @ViewBuilder
    private func buildBody() -> some View {
        Group {
            if let view = viewModel?.mainView {
                if coordinator.isTabCoordinable == true {
                    view
                } else {
                    
#if os(macOS)
                    navigationStackMacOS(rootView: view)
#else
                    addSheetTo(view: navigationStack(rootView: view))
#endif
                }
            } else {
                Color.white.opacity(0.01)
                    .environment(\.coordinator, nil)
            }
        }
    }
    
    @ViewBuilder
    private func addSheetTo(view: (some View)?) -> some View {
        if let router = viewModel {
            view.sheetCoordinator(
                coordinator: router.sheetCoordinator,
                coordinatorType: { [weak coordinator] in return coordinator },
                onDissmis: { index in Task { @MainActor [weak router = router] in
                    guard let router else { return }
                    if !router.isCoordinator {
                        await router.removeItemFromSheetCoordinator(at: index)
                    }
                }},
                onDisappear: { index in Task { @MainActor [weak router = router] in
                    guard let router else { return }
                    if router.isCoordinator {
                        await router.sheetDidDismiss.send(())
                        await router.removeItemFromSheetCoordinator(at: index)
                    } else {
                        await router.sheetCoordinator.onFinish.send(index)
                    }
                }}
            )
        }
    }
    
    @ViewBuilder
    private func navigationStack(rootView: (some View)?) -> some View {
        if let router = viewModel {
            NavigationStack(
                path: Binding(get: { router.items }, set: { newPath in
                    // A newly created stack can reset itself with an empty path before it
                    // first appears (e.g. the detail column of a split view after the
                    // sidebar selection changes). Ignoring that write isn't enough: the
                    // stack has already reset internally and never re-reads the path. So
                    // let the reset happen, then put the routes back on the next runloop
                    // so the stack is rebuilt from them. A user can't pop before the
                    // stack appears, so this never swallows a real pop.
                    if !hasStackAppeared, newPath.isEmpty, !router.items.isEmpty {
                        let saved = router.items
                        router.items = newPath
                        DispatchQueue.main.async {
                            var transaction = Transaction()
                            transaction.disablesAnimations = true
                            withTransaction(transaction) { router.items = saved }
                            popOccurred = false
                        }
                        return
                    }
                    router.items = newPath
                }),
                root: {
                    rootView?
                        .environment(\.coordinator, coordinator)
                        .navigationDestination(for: C.Route.self) {
                            $0.onDisappear { Task{
                                if popOccurred { await viewModel?.didPop.send(()) }
                                popOccurred = false
                            }}.environment(\.coordinator, coordinator)
                        }
                })
            .transaction { $0.disablesAnimations = !router.animated }
            .onAppear { hasStackAppeared = true }
            .onChange(of: router.items) { oldValue, newValue in
                if newValue.count < oldValue.count { popOccurred = true }
                onChangeItems()
            }
        }
    }
    
    // --------------------------------------------------------------------
    // MARK: MacOS
    // --------------------------------------------------------------------
    
    @ViewBuilder
    private func navigationStackMacOS(rootView: (some View)?) -> some View {
        if let router = viewModel {
            NavigationStack(
                path: Binding(get: { router.items }, set: { newPath in
                    // A newly created stack can reset itself with an empty path before it
                    // first appears (e.g. the detail column of a split view after the
                    // sidebar selection changes). Ignoring that write isn't enough: the
                    // stack has already reset internally and never re-reads the path. So
                    // let the reset happen, then put the routes back on the next runloop
                    // so the stack is rebuilt from them. A user can't pop before the
                    // stack appears, so this never swallows a real pop.
                    if !hasStackAppeared, newPath.isEmpty, !router.items.isEmpty {
                        let saved = router.items
                        router.items = newPath
                        DispatchQueue.main.async {
                            var transaction = Transaction()
                            transaction.disablesAnimations = true
                            withTransaction(transaction) { router.items = saved }
                            popOccurred = false
                        }
                        return
                    }
                    router.items = newPath
                }),
                root: {
                    addSheetTo(view: rootView)
                        .environment(\.coordinator, coordinator)
                        .navigationDestination(for: C.Route.self) {
                            addSheetTo(view: $0).onDisappear { Task{
                                if popOccurred { await viewModel?.didPop.send(()) }
                                popOccurred = false
                            }}.environment(\.coordinator, coordinator)
                        }
                })
            .transaction { $0.disablesAnimations = !router.animated }
            .onAppear { hasStackAppeared = true }
            .onChange(of: router.items) { oldValue, newValue in
                if newValue.count < oldValue.count { popOccurred = true }
                onChangeItems()
            }
        }
    }
    
    // --------------------------------------------------------------------
    // MARK: Helper functions
    // --------------------------------------------------------------------
    
    private func onChangeItems() {
        Task { await viewModel?.syncItems() }
    }
}

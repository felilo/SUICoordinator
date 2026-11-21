//
//  SheetCoordinatorView.swift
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
struct SheetCoordinatorView: ViewModifier {
    
    typealias Action = ((String) -> Void)
    typealias Value = AnyViewAlias
    
    @Bindable var coordinator: SheetCoordinator<Value>
    @State var index = 0
    
    public var isLast: Bool
    
    let coordinatorType: (() -> AnyCoordinatorType?)?
    public var onDissmis: ActionClosure?
    public var onDidLoad: ActionClosure?
    public var onDisappear: ActionClosure?
    
    @ViewBuilder
    func body(content: Content) -> some View {
        content
            .overlay {
                VStack {
                    SheetView(
                        index: index,
                        items: $coordinator.items,
                        transitionStyle: coordinator.lastPresentationStyle,
                        animated: coordinator.animated ?? true,
                        content: buildContent,
                        onDidLoad: onDidLoad,
                        onDismiss: onDissmis
                    )
                    .hidden($coordinator.items.isEmpty || isLast)
                }
            }
    }
    
    private func buildContent(
        with index: Int,
        item: SheetItem<Value>
    ) -> some View {
        let view = item.view()?
            .environment(\.coordinator, item.isCoordinator ? nil : coordinatorType?())
            .asAnyView()
            .accessibilityAddTraits(.isModal)
            .onDisappear { onDisappear?("\(index)")}
            .sheetCoordinator(
                coordinator: coordinator,
                index: coordinator.getNextIndex(index),
                isLast: coordinator.isLastIndex(index),
                coordinatorType: coordinatorType,
                onDissmis: onDissmis,
                onDidLoad: onDidLoad
            )
        return addSheet(to: view, with: item.presentationStyle)
    }
    
    @ViewBuilder
    private func addSheet(
        to content: some View,
        with presentationStyle: TransitionPresentationStyle
    ) -> some View {
        switch presentationStyle {
            case .detents(let data): content.presentationDetents(data)
            default: content
        }
    }
}

@available(iOS 17.0, *)
extension View {
    func hidden(_ isHidden: Bool) -> some View {
        self.frame(maxHeight: !isHidden ? .infinity : 0)
            .opacity(!isHidden ? 1 : 0)
    }
}

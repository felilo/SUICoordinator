//
//  ClearBackgroundViewModifier.swift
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

#if canImport(UIKit)
struct ClearBackgroundView: UIViewRepresentable {
    func makeUIView(context: Context) -> some UIView {
        let view = UIView()
        DispatchQueue.main.async {
            view.superview?.superview?.backgroundColor = .clear
        }
        return view
    }
    func updateUIView(_ uiView: UIViewType, context: Context) { }
}
#endif

struct ClearBackgroundViewModifier: ViewModifier {

    let condition: Bool

    func body(content: Content) -> some View {
        if condition {
#if canImport(UIKit)
            if #available(iOS 16.4, *) {
                content
                    .presentationBackground(.clear)
            } else {
                content
                    .background(ClearBackgroundView())
            }
#else
            content
#endif
        } else {
            content
        }
    }
}


struct PresentationSizingPagePortingModifier: ViewModifier {
    func body(content: Content) -> some View {
        
#if os(macOS)
        if #available(macOS 15.0, *) {
            content
                .presentationSizing(.page)
        } else {
            content
        }
#else
        content
#endif
    }
}

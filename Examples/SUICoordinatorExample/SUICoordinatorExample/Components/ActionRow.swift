//
//  ActionRow.swift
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

/// A styled, tappable row for the example app's action lists.
///
/// Place it directly inside a `List`. It renders an optional leading icon, a headline title and an
/// optional trailing icon (a chevron by default) on a rounded, shadowed card with the row separator
/// hidden.
///
/// The action is `async` and is run inside a `Task` on tap, so callers can pass coordinator or
/// view model calls directly:
/// ```swift
/// List {
///     ActionRow(title: "Presents SheetView", systemImage: "rectangle.bottomthird.inset.fill") {
///         await coordinator?.presentSheet()
///     }
///     .accessibilityIdentifier("btn_presentsSheetView")
/// }
/// ```
struct ActionRow: View {

    /// Text displayed in the row.
    private let title: String

    /// SF Symbol name shown at the leading edge, or `nil` to omit the icon.
    private let systemImage: String?

    /// SF Symbol name shown at the trailing edge, or `nil` to omit the icon.
    private let trailingSystemImage: String?

    /// Async closure executed on tap.
    private let action: () async -> Void

    /// Creates an action row.
    ///
    /// - Parameters:
    ///   - title: Text displayed in the row.
    ///   - systemImage: SF Symbol name shown at the leading edge. Defaults to `nil` (no icon).
    ///   - trailingSystemImage: SF Symbol name shown at the trailing edge. Defaults to
    ///     `"chevron.right"`; pass `nil` to hide it.
    ///   - action: Async closure executed on tap.
    init(
        title: String,
        systemImage: String? = nil,
        trailingSystemImage: String? = "chevron.right",
        action: @escaping () async -> Void
    ) {
        self.title = title
        self.systemImage = systemImage
        self.trailingSystemImage = trailingSystemImage
        self.action = action
    }

    var body: some View {
        Button {
            Task { await action() }
        } label: {
            label
        }
        .contentShape(Rectangle())
        .padding(.all, 8)
        .listRowBackground(background)
        .listRowSeparator(.hidden)
    }

    /// The row content: an optional leading icon, a headline title, a spacer, and an optional trailing icon.
    private var label: some View {
        HStack(spacing: 16) {
            if let systemImage {
                Image(systemName: systemImage)
                    .font(.title2.weight(.medium))
                    .foregroundColor(.blue)
                    .frame(width: 30)
            }

            Text(title)
                .font(.headline)
                .foregroundColor(.white)

            Spacer()

            if let trailingSystemImage {
                Image(systemName: trailingSystemImage)
                    .font(.body.weight(.semibold))
                    .foregroundColor(Color(white: 0.7))
            }
        }
    }

    /// The rounded, shadowed card drawn behind the row.
    private var background: some View {
        RoundedRectangle(cornerRadius: 12)
            .shadow(
                color: Color.black.opacity(0.5),
                radius: 5,
                x: 0,
                y: 4
            )
            .padding(.vertical, 8)
            .padding(.horizontal, 16)
    }
}

#Preview {
    List {
        ActionRow(title: "With icon", systemImage: "sparkles") {}
        ActionRow(title: "Without icon") {}
        ActionRow(title: "Custom trailing", systemImage: "sparkles", trailingSystemImage: "arrow.up.right") {}
        ActionRow(title: "No trailing", trailingSystemImage: nil) {}
    }
    .listStyle(.plain)
    .background(Color.gray)
}

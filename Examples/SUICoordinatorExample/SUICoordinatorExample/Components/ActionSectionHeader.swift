//
//  ActionSectionHeader.swift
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

/// A section header for the example app's action lists, made of a title and a short description
/// of the library features the section's `ActionRow`s demonstrate.
///
/// ```swift
/// Section {
///     ActionRow(title: "Presents SheetView") { ... }
/// } header: {
///     ActionSectionHeader(title: "Navigation", description: "Navigation features of the library.")
/// }
/// ```
struct ActionSectionHeader: View {

    /// Section title.
    private let title: String

    /// Short explanation of what the section's actions demonstrate.
    private let description: String

    /// Creates a section header.
    ///
    /// - Parameters:
    ///   - title: Section title.
    ///   - description: Short explanation of what the section's actions demonstrate.
    init(title: String, description: String) {
        self.title = title
        self.description = description
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.title3.bold())
                .foregroundColor(.white)

            Text(description)
                .font(.subheadline)
                .foregroundColor(Color(white: 0.9))
        }
        .textCase(nil)
        .padding(.bottom, 4)
    }
}

#Preview {
    List {
        Section {
            ActionRow(title: "Row", systemImage: "sparkles") {}
        } header: {
            ActionSectionHeader(title: "Title", description: "A short description of the section.")
        }
    }
    .scrollContentBackground(.hidden)
    .background(Color.gray)
}

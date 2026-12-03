//
//  NavigationActionListDetailViewModel.swift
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

import Foundation

@MainActor
@Observable
class NavigationActionListDetailViewModel {
    
    let coordinator: HomeCoordinator
    var title: String
    /// Seconds since the screen was first shown. Lives here (not in the view) so it keeps counting
    /// and keeps its value when the view is recreated.
    private(set) var counter = 0
    
    @ObservationIgnored
    private var timerTask: Task<Void, Never>?
    
    init(coordinator: HomeCoordinator, title: String) {
        self.coordinator = coordinator
        self.title = title
        timerTask = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(1))
                self?.counter += 1
            }
        }
    }
    
    deinit { timerTask?.cancel() }
    
    func presentSheet() async {
        await coordinator.presentSheet()
    }
    
    func presentFullscreen() async {
        await coordinator.presentFullscreen()
    }
    
    func presentViewWithCustomPresentation() async {
        await coordinator.presentViewWithCustomPresentation()
    }
    
    func presentDetentsView() async {
        await coordinator.presentDetents()
    }
    
    func navigateToPushView() async {
        await coordinator.navigateToPushView()
    }
    
    func close() async {
        await coordinator.close()
    }
    
    func finish() async {
        await coordinator.finish()
    }
    
    @MainActor func restartCoordinator() async {
        await coordinator.restart()
    }
    
    @MainActor func presentCustomTabCoordinator() async {
        await coordinator.presentCustomTabCoordinator()
    }
}

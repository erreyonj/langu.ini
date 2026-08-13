import Foundation
import SwiftUI
import Combine

@MainActor
final class AppModel: ObservableObject {
    enum Route: Equatable {
        case boot
        case home
        case catchphrase
        case sentenceBuilder
        case glossary
        case addWord
    }

    @Published var route: Route = .boot
    @Published var isReady = false
    @Published var bootMessage = "langu.ini"

    let container: AppContainer

    init(container: AppContainer = AppContainer()) {
        self.container = container
    }

    func bootstrap() async {
        bootMessage = "langu.ini"
        await container.contentRepository.load()
        try? await Task.sleep(nanoseconds: 700_000_000)
        isReady = true
        withAnimation(.easeOut(duration: 0.35)) {
            route = .home
        }
    }

    func goHome() {
        withAnimation(.easeInOut(duration: 0.25)) {
            route = .home
        }
    }

    func open(_ route: Route) {
        withAnimation(.easeInOut(duration: 0.25)) {
            self.route = route
        }
    }
}

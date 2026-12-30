import Observation

enum Level: Hashable, Sendable {
    case shelf(Int)
    case daily
}

enum Route: Hashable, Sendable {
    case shelves
    case board(Level)
    case glazes
    case settings
}

@MainActor
@Observable
final class Router {
    var path: [Route] = []

    func open(_ route: Route) {
        path.append(route)
    }

    func back() {
        if !path.isEmpty { path.removeLast() }
    }

    func home() {
        path.removeAll()
    }

    func swap(to route: Route) {
        if path.isEmpty {
            path.append(route)
        } else {
            path[path.count - 1] = route
        }
    }
}

import SwiftUI
import LogLensKit

/// Shows loading, error (with retry) or the loaded content. Every screen uses this.
struct LoadableView<Value: Sendable, Content: View>: View {
    let state: Loadable<Value>
    let retry: @MainActor () async -> Void
    let content: (Value) -> Content

    init(_ state: Loadable<Value>, retry: @escaping @MainActor () async -> Void, @ViewBuilder content: @escaping (Value) -> Content) {
        self.state = state
        self.retry = retry
        self.content = content
    }

    var body: some View {
        switch state {
        case .idle, .loading:
            ProgressView("Loading…")
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        case .failed(let error):
            ContentUnavailableView {
                Label("Couldn't load this", systemImage: error == .offline ? "wifi.slash" : "exclamationmark.triangle")
            } description: {
                Text(error.userMessage)
            } actions: {
                Button("Try again") { Task { await retry() } }
                    .buttonStyle(.borderedProminent)
            }
        case .loaded(let value):
            content(value)
        }
    }
}

#Preview("Error") {
    LoadableView(Loadable<Int>.failed(.offline), retry: {}) { Text("\($0)") }
}

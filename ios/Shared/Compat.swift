import SwiftUI
import UIKit

// Shims for SwiftUI API that only exists on iOS 16+, so the iOS 15 build keeps the same behaviour
// without rewriting every call site.

// MARK: - LabeledContent (iOS 16+)

/// A secondary label on the leading side, the content trailing and right-aligned, as it renders
/// inside a Form row.
struct LabeledContent<Label: View, Content: View>: View {
    private let label: Label
    private let content: Content

    init(@ViewBuilder content: () -> Content, @ViewBuilder label: () -> Label) {
        self.content = content()
        self.label = label()
    }

    init(_ title: String, @ViewBuilder content: () -> Content) where Label == Text {
        self.init(content: content, label: { Text(title) })
    }

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            label.foregroundColor(.secondary)
            Spacer(minLength: 12)
            content.multilineTextAlignment(.trailing)
        }
    }
}

extension LabeledContent where Label == Text, Content == Text {
    init(_ title: String, value: String) {
        self.init(content: { Text(value) }, label: { Text(title) })
    }
}

// MARK: - ContentUnavailableView (iOS 17+)

/// A big symbol, a title, an optional note and an optional action, laid out the way
/// `ContentUnavailableView` does it.
struct EmptyState: View {
    var symbol: String
    var title: String
    var note: String?
    var actionTitle: String?
    var action: (() -> Void)?

    init(symbol: String, title: String, note: String? = nil,
         actionTitle: String? = nil, action: (() -> Void)? = nil) {
        self.symbol = symbol
        self.title = title
        self.note = note
        self.actionTitle = actionTitle
        self.action = action
    }

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: symbol)
                .font(.system(size: 44))
                .foregroundColor(.secondary)
            Text(title).font(.headline)
            if let note {
                Text(note)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
            if let action, let actionTitle {
                Button(actionTitle, action: action).buttonStyle(.bordered)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 24)
    }
}

// MARK: - ShareLink (iOS 16+)

/// A button that opens the system share sheet with `items`. `ShareSheet` itself already exists in
/// DiagnosticsView; this only replaces `ShareLink(item:)`, which is iOS 16+.
struct ShareButton<Label: View>: View {
    private let items: [Any]
    private let label: Label
    @State private var showing = false

    init<I>(_ items: [I], @ViewBuilder label: () -> Label) {
        self.items = items
        self.label = label()
    }

    var body: some View {
        Button { showing = true } label: { label }
            .sheet(isPresented: $showing) { ShareSheet(items: items) }
    }
}

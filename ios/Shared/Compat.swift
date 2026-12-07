import SwiftUI
import UIKit

// Shims for SwiftUI / concurrency API that only exists on iOS 16+, so the iOS 15 build keeps the same
// behaviour without rewriting every call site.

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

    init(_ title: LocalizedStringKey, @ViewBuilder content: () -> Content) where Label == Text {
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
    init(_ title: LocalizedStringKey, value: String) {
        self.init(content: { Text(value) }, label: { Text(title) })
    }
}

// MARK: - ContentUnavailableView (iOS 17+)

/// A big symbol, a title, an optional note and an optional action, laid out the way
/// `ContentUnavailableView` does it. Named `CompatEmptyState` because `EmptyState` is already the
/// app's own face-and-title view (Theme.swift).
struct CompatEmptyState: View {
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

// MARK: - TextField(axis:) (iOS 16+)

/// A multi-line text field with a placeholder, standing in for
/// `TextField(placeholder, text:, axis: .vertical)`.
struct CompatTextArea: View {
    @Binding var text: String
    var placeholder: String
    var minHeight: CGFloat = 64

    var body: some View {
        ZStack(alignment: .topLeading) {
            if text.isEmpty {
                Text(placeholder)
                    .foregroundColor(Color(UIColor.placeholderText))
                    .padding(.top, 8)
                    .padding(.leading, 5)
                    .allowsHitTesting(false)
            }
            TextEditor(text: $text)
                .frame(minHeight: minHeight)
                .padding(.horizontal, -4)
        }
    }
}

// MARK: - Text(timerInterval:) (iOS 16+)

/// A seconds-since counter, standing in for `Text(timerInterval:countsDown:)`. TimelineView is iOS 15.
struct ElapsedText: View {
    let since: Date

    var body: some View {
        TimelineView(.periodic(from: Date(), by: 1)) { context in
            Text(verbatim: Self.format(context.date.timeIntervalSince(since)))
        }
    }

    static func format(_ seconds: Double) -> String {
        let total = max(0, Int(seconds.rounded()))
        let h = total / 3600, m = (total % 3600) / 60, s = total % 60
        return h > 0 ? String(format: "%d:%02d:%02d", h, m, s) : String(format: "%d:%02d", m, s)
    }
}

// MARK: - keyframeAnimator (iOS 17+)

/// A short rotation wiggle, standing in for `keyframeAnimator(initialValue:trigger:keyframes:)`.
struct Wiggler: ViewModifier {
    let trigger: Int
    @State private var angle: Double = 0

    func body(content: Content) -> some View {
        content
            .rotationEffect(.degrees(angle))
            .onChange(of: trigger) { _ in
                step(-12, 0.10, after: 0)
                step(10, 0.12, after: 0.10)
                step(-6, 0.12, after: 0.22)
                step(0, 0.20, after: 0.34)
            }
    }

    private func step(_ degrees: Double, _ duration: Double, after delay: Double) {
        DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
            withAnimation(.easeInOut(duration: duration)) { angle = degrees }
        }
    }
}

extension View {
    /// Rotation wiggle on the `trigger` (each increment plays it once).
    func wiggle(trigger: Int) -> some View { modifier(Wiggler(trigger: trigger)) }
}

// MARK: - Task.sleep(for:) (iOS 16+)

extension Task where Success == Never, Failure == Never {
    /// `Task.sleep(for: .seconds(n))`, which needs iOS 16.
    static func sleep(seconds: Double) async throws {
        try await Task.sleep(nanoseconds: UInt64(max(0, seconds) * 1_000_000_000))
    }

    /// `Task.sleep(for: .milliseconds(n))`, which needs iOS 16.
    static func sleep(milliseconds: Double) async throws {
        try await Task.sleep(nanoseconds: UInt64(max(0, milliseconds) * 1_000_000))
    }
}

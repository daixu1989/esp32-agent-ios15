import SwiftUI

/// Home's readiness at a glance: board, mirroring, mouse, pointer and model. A problem chip turns orange;
/// tapping it opens the setup page that fixes it.
struct StatusChips: View {
    @ObservedObject var app: AppModel
    @ObservedObject var board: BoardLink
    @ObservedObject var pointer: Pointer
    @ObservedObject var calibrator: AutoCalibrator

    var body: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 96), spacing: Space.s)], spacing: Space.s) {
            chip("Board", "cable.connector", ok: board.connected, page: .connect)
            chip("Mirroring", "rectangle.on.rectangle", ok: board.connected && board.status?.ap == "streaming", page: .see)
            chip("Mouse", "cursorarrow", ok: board.connected && board.status?.usb == "ok", page: .act)
            chip(calibrator.busy ? "Calibrating" : "Pointer", "scope", ok: pointer.calibrated, busy: calibrator.busy, page: .act)
            chip("Model", "brain", ok: app.modelReady && app.modelOK != false, page: .brain)
        }
        .padding(.horizontal, Space.l)
    }

    private func chip(_ title: LocalizedStringKey, _ symbol: String, ok: Bool, busy: Bool = false,
                      page: SetupPage) -> some View {
        Button {
            Haptics.tick()
            app.setupPage = page
        } label: {
            HStack(spacing: 5) {
                if busy {
                    ProgressView().controlSize(.mini)
                } else {
                    Image(systemName: ok ? "checkmark.circle.fill" : symbol)
                        .foregroundStyle(ok ? Palette.ok : Palette.warning)
                }
                Text(title)
            }
            .font(.footnote.weight(.medium))
            .foregroundStyle(ok ? Color.primary : Palette.warning)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(Capsule().fill(ok ? Palette.surface : Palette.warning.opacity(0.14)))
        }
        .buttonStyle(.plain)
        .accessibilityValue(Text(ok ? "Ready" : "Needs setup"))
        .animation(.spring(response: 0.35, dampingFraction: 0.8), value: ok)
    }
}

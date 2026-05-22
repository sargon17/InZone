import SwiftUI

struct ControlPopover: View {
    @EnvironmentObject private var timer: SessionTimer
    @Environment(\.openSettings) private var openSettings

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            TimerStatusView()
                .environmentObject(timer)

            HStack(spacing: 8) {
                Button(timer.primaryActionTitle) {
                    timer.primaryAction()
                }
                .keyboardShortcut(.defaultAction)

                Button("Skip") {
                    timer.skip()
                }
                .disabled(timer.currentKind == nil)

                Button("Reset", role: .destructive) {
                    timer.reset()
                }
                .disabled(timer.phase == .idle)
            }

            Divider()

            HStack {
                Button("Settings") {
                    openSettings()
                }

                Spacer()

                Button("Quit") {
                    NSApplication.shared.terminate(nil)
                }
            }
        }
        .padding(18)
        .frame(width: 320)
    }
}

#Preview {
    ControlPopover()
        .environmentObject(SessionTimer())
}

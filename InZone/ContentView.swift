import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var timer: SessionTimer
    @Environment(\.openSettings) private var openSettings

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            VStack(alignment: .leading, spacing: 8) {
                Text("InZone")
                    .font(.largeTitle.weight(.semibold))

                Text(statusText)
                    .foregroundStyle(.secondary)
            }

            TimerStatusView()
                .environmentObject(timer)

            HStack {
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

                Spacer()

                Button("Settings") {
                    openSettings()
                }
            }
        }
        .padding(28)
        .frame(minWidth: 460, minHeight: 280)
    }

    private var statusText: String {
        switch timer.phase {
        case .idle:
            "Ready to start a focus session."
        case .running:
            "\(timer.currentKind?.title ?? "Session") running."
        case .paused:
            "\(timer.currentKind?.title ?? "Session") paused."
        case .boundary(let next):
            "Ready to start \(next.title.lowercased())."
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(SessionTimer())
}

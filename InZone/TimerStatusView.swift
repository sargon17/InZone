import SwiftUI

struct TimerStatusView: View {
    @EnvironmentObject private var timer: SessionTimer

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .firstTextBaseline) {
                Text(title)
                    .font(.title3.weight(.medium))

                Spacer()

                Text(SessionTimer.format(timer.remainingTime))
                    .font(.system(size: 44, weight: .semibold, design: .rounded))
                    .monospacedDigit()
            }

            ProgressView(value: timer.progress)
                .progressViewStyle(.linear)

            Text(detail)
                .font(.callout)
                .foregroundStyle(.secondary)
        }
    }

    private var title: String {
        switch timer.phase {
        case .idle:
            "Focus"
        case .running, .paused:
            timer.currentKind?.title ?? "Session"
        case .boundary(let next):
            "Next: \(next.title)"
        }
    }

    private var detail: String {
        switch timer.phase {
        case .idle:
            "Start when you are ready."
        case .running:
            "Focus sessions completed: \(timer.completedFocusSessions)"
        case .paused:
            "Paused. Resume when you are ready."
        case .boundary:
            "The next session will not start automatically."
        }
    }
}

#Preview {
    TimerStatusView()
        .environmentObject(SessionTimer())
        .padding()
}

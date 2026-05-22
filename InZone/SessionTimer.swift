import Combine
import Foundation
import UserNotifications

@MainActor
final class SessionTimer: ObservableObject {
    enum Phase: Equatable {
        case idle
        case running
        case paused
        case boundary(next: SessionKind)
    }

    @Published private(set) var phase: Phase = .idle
    @Published private(set) var currentKind: SessionKind?
    @Published private(set) var completedFocusSessions = 0
    @Published private var tickDate = Date()

    private var runStartedAt: Date?
    private var remainingAtRunStart: TimeInterval = 0
    private var currentDuration: TimeInterval = 0
    private var ticker: Timer?

    var remainingTime: TimeInterval {
        switch phase {
        case .idle:
            return TimerSettings.current.duration(for: .focus)
        case .running:
            guard let runStartedAt else { return 0 }
            return max(0, remainingAtRunStart - tickDate.timeIntervalSince(runStartedAt))
        case .paused, .boundary:
            return max(0, remainingAtRunStart)
        }
    }

    var progress: Double {
        guard currentDuration > 0 else { return 0 }
        return 1 - (remainingTime / currentDuration)
    }

    var menuBarTitle: String {
        switch phase {
        case .idle:
            return "InZone"
        case .running:
            return "\(currentKind?.menuSymbol ?? "◉") \(Self.format(remainingTime))"
        case .paused:
            return "Ⅱ \(Self.format(remainingTime))"
        case .boundary(let next):
            return "▶ \(next.boundaryTitle)"
        }
    }

    var primaryActionTitle: String {
        switch phase {
        case .idle:
            return "Start Focus"
        case .running:
            return "Pause"
        case .paused:
            return "Resume"
        case .boundary(let next):
            return "Start \(next.boundaryTitle)"
        }
    }

    func primaryAction() {
        switch phase {
        case .idle:
            start(.focus)
        case .running:
            pause()
        case .paused:
            resume()
        case .boundary(let next):
            start(next)
        }
    }

    func skip() {
        guard currentKind != nil else { return }
        advanceToNextSession(countCompletedFocus: false, sendNotification: false)
    }

    func reset() {
        stopTicker()
        phase = .idle
        currentKind = nil
        completedFocusSessions = 0
        runStartedAt = nil
        remainingAtRunStart = 0
        currentDuration = 0
        tickDate = Date()
    }

    func settingsDidChange() {
        objectWillChange.send()
    }

    private func start(_ kind: SessionKind) {
        let duration = TimerSettings.current.duration(for: kind)

        currentKind = kind
        currentDuration = duration
        remainingAtRunStart = duration
        runStartedAt = Date()
        tickDate = Date()
        phase = .running
        startTicker()
        requestNotificationPermission()
    }

    private func pause() {
        remainingAtRunStart = remainingTime
        runStartedAt = nil
        phase = .paused
        stopTicker()
    }

    private func resume() {
        runStartedAt = Date()
        tickDate = Date()
        phase = .running
        startTicker()
    }

    private func startTicker() {
        stopTicker()
        ticker = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            guard let timer = self else { return }

            Task { @MainActor in
                timer.handleTick()
            }
        }
    }

    private func stopTicker() {
        ticker?.invalidate()
        ticker = nil
    }

    private func handleTick() {
        tickDate = Date()

        guard phase == .running, remainingTime <= 0 else { return }

        let completedKind = currentKind
        sendCompletionNotification(for: completedKind)
        advanceToNextSession(countCompletedFocus: completedKind == .focus, sendNotification: false)
    }

    private func advanceToNextSession(countCompletedFocus: Bool, sendNotification: Bool) {
        let completedKind = currentKind

        stopTicker()

        if countCompletedFocus {
            completedFocusSessions += 1
        }

        if sendNotification {
            sendCompletionNotification(for: completedKind)
        }

        start(nextSessionKind(after: completedKind))
    }

    private func nextSessionKind(after kind: SessionKind?) -> SessionKind {
        guard kind == .focus else {
            return .focus
        }

        let settings = TimerSettings.current
        let isLongBreakDue = completedFocusSessions > 0 && completedFocusSessions.isMultiple(of: settings.longBreakInterval)
        return isLongBreakDue ? .longBreak : .shortBreak
    }

    private func requestNotificationPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { _, _ in }
    }

    private func sendCompletionNotification(for kind: SessionKind?) {
        guard let kind else { return }

        let content = UNMutableNotificationContent()
        content.title = "\(kind.title) complete"
        content.body = kind == .focus ? "Break started." : "Focus started."
        content.sound = .default

        let request = UNNotificationRequest(
            identifier: UUID().uuidString,
            content: content,
            trigger: nil
        )

        UNUserNotificationCenter.current().add(request)
    }

    static func format(_ timeInterval: TimeInterval) -> String {
        let totalSeconds = max(0, Int(ceil(timeInterval)))
        let minutes = totalSeconds / 60
        let seconds = totalSeconds % 60

        return "\(minutes):\(String(format: "%02d", seconds))"
    }
}

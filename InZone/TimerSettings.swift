import Foundation

enum TimerSettingKey {
    static let focusMinutes = "focusMinutes"
    static let shortBreakMinutes = "shortBreakMinutes"
    static let longBreakMinutes = "longBreakMinutes"
    static let longBreakInterval = "longBreakInterval"
}

struct TimerSettings {
    static let focusMinuteRange = 1...180
    static let shortBreakMinuteRange = 1...60
    static let longBreakMinuteRange = 1...120
    static let longBreakIntervalRange = 2...12

    var focusMinutes: Int
    var shortBreakMinutes: Int
    var longBreakMinutes: Int
    var longBreakInterval: Int

    static let defaults = TimerSettings(
        focusMinutes: 25,
        shortBreakMinutes: 5,
        longBreakMinutes: 15,
        longBreakInterval: 4
    )

    static var current: TimerSettings {
        let defaults = UserDefaults.standard

        return TimerSettings(
            focusMinutes: clamped(
                defaults.integer(forKey: TimerSettingKey.focusMinutes),
                fallback: Self.defaults.focusMinutes,
                range: focusMinuteRange
            ),
            shortBreakMinutes: clamped(
                defaults.integer(forKey: TimerSettingKey.shortBreakMinutes),
                fallback: Self.defaults.shortBreakMinutes,
                range: shortBreakMinuteRange
            ),
            longBreakMinutes: clamped(
                defaults.integer(forKey: TimerSettingKey.longBreakMinutes),
                fallback: Self.defaults.longBreakMinutes,
                range: longBreakMinuteRange
            ),
            longBreakInterval: clamped(
                defaults.integer(forKey: TimerSettingKey.longBreakInterval),
                fallback: Self.defaults.longBreakInterval,
                range: longBreakIntervalRange
            )
        )
    }

    func duration(for kind: SessionKind) -> TimeInterval {
        let minutes: Int

        switch kind {
        case .focus:
            minutes = focusMinutes
        case .shortBreak:
            minutes = shortBreakMinutes
        case .longBreak:
            minutes = longBreakMinutes
        }

        return TimeInterval(minutes * 60)
    }

    private static func clamped(_ value: Int, fallback: Int, range: ClosedRange<Int>) -> Int {
        let usableValue = value == 0 ? fallback : value
        return min(max(usableValue, range.lowerBound), range.upperBound)
    }
}

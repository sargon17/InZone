import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var timer: SessionTimer

    @AppStorage(TimerSettingKey.focusMinutes) private var focusMinutes = TimerSettings.defaults.focusMinutes
    @AppStorage(TimerSettingKey.shortBreakMinutes) private var shortBreakMinutes = TimerSettings.defaults.shortBreakMinutes
    @AppStorage(TimerSettingKey.longBreakMinutes) private var longBreakMinutes = TimerSettings.defaults.longBreakMinutes
    @AppStorage(TimerSettingKey.longBreakInterval) private var longBreakInterval = TimerSettings.defaults.longBreakInterval

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            settingsSection("Session Windows") {
                minuteField(
                    "Focus",
                    value: $focusMinutes,
                    range: TimerSettings.focusMinuteRange
                )

                minuteField(
                    "Short break",
                    value: $shortBreakMinutes,
                    range: TimerSettings.shortBreakMinuteRange
                )

                minuteField(
                    "Long break",
                    value: $longBreakMinutes,
                    range: TimerSettings.longBreakMinuteRange
                )
            }

            settingsSection("Cycle") {
                numberField(
                    "Long break after",
                    value: $longBreakInterval,
                    range: TimerSettings.longBreakIntervalRange,
                    suffix: "focus sessions"
                )
            }

            Spacer(minLength: 0)
        }
        .padding(28)
        .frame(width: 520, height: 340, alignment: .topLeading)
        .onDisappear(perform: clampValues)
    }

    private func settingsSection<Content: View>(
        _ title: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.headline)

            VStack(spacing: 0) {
                content()
            }
            .background(.quaternary.opacity(0.35), in: RoundedRectangle(cornerRadius: 8))
        }
    }

    private func minuteField(_ title: String, value: Binding<Int>, range: ClosedRange<Int>) -> some View {
        numberField(title, value: value, range: range, suffix: "min")
    }

    private func numberField(
        _ title: String,
        value: Binding<Int>,
        range: ClosedRange<Int>,
        suffix: String
    ) -> some View {
        HStack {
            Text(title)
                .frame(width: 160, alignment: .leading)

            Spacer()

            TextField(
                "",
                value: value,
                format: .number
            )
            .textFieldStyle(.roundedBorder)
            .multilineTextAlignment(.trailing)
            .monospacedDigit()
            .frame(width: 72)
            .onChange(of: value.wrappedValue) { _, newValue in
                value.wrappedValue = clamped(newValue, range: range)
                timer.settingsDidChange()
            }
            .onSubmit {
                value.wrappedValue = clamped(value.wrappedValue, range: range)
                timer.settingsDidChange()
            }

            Stepper("", value: value, in: range)
                .labelsHidden()
                .frame(width: 46)

            Text(suffix)
                .frame(width: 116, alignment: .leading)
                .foregroundStyle(.secondary)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .overlay(alignment: .bottom) {
            Divider()
                .padding(.leading, 16)
        }
    }

    private func clampValues() {
        focusMinutes = clamped(focusMinutes, range: TimerSettings.focusMinuteRange)
        shortBreakMinutes = clamped(shortBreakMinutes, range: TimerSettings.shortBreakMinuteRange)
        longBreakMinutes = clamped(longBreakMinutes, range: TimerSettings.longBreakMinuteRange)
        longBreakInterval = clamped(longBreakInterval, range: TimerSettings.longBreakIntervalRange)
        timer.settingsDidChange()
    }

    private func clamped(_ value: Int, range: ClosedRange<Int>) -> Int {
        min(max(value, range.lowerBound), range.upperBound)
    }
}

#Preview {
    SettingsView()
        .environmentObject(SessionTimer())
}

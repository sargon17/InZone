# InZone

InZone helps a macOS user enter and maintain focused working sessions with a lightweight timer that stays visible outside the main app window.

## Language

**Session Timer**:
A countdown used to structure one focused working period.
_Avoid_: Pomodoro timer, generic timer

**Focus Session**:
A single focused working period inside a **Session Cycle**.
_Avoid_: Work block, pomodoro

**Break Session**:
A single recovery period between **Focus Sessions**.
_Avoid_: Pause, rest timer

**Short Break Session**:
A five-minute **Break Session** after most completed **Focus Sessions**.
_Avoid_: Break, mini break

**Long Break Session**:
A fifteen-minute **Break Session** after every fourth completed **Focus Session**.
_Avoid_: Big break, extended break

**Session Cycle**:
A repeatable sequence of **Focus Sessions** and **Break Sessions**.
_Avoid_: Pomodoro, round

**Session Boundary**:
The manual handoff point after one session ends and before the next session starts.
_Avoid_: Auto-start, transition

**Pause**:
A temporary stop that preserves the current session type and remaining time.
_Avoid_: Break, stop

**Skip**:
An explicit action that ends the current session early and moves to the next **Session Boundary**.
_Avoid_: Reset, finish

**Reset**:
An explicit action that cancels the current **Session Cycle** and returns the app to idle.
_Avoid_: Stop, restart

**Menu Bar Counter**:
The always-visible macOS menu bar display for the current **Session Timer**.
_Avoid_: Toolbar counter, status text

**Counter State**:
The compact menu bar representation of whether the current timer is idle, focusing, breaking, paused, or waiting at a **Session Boundary**.
_Avoid_: Timer label, status message

**Settings Window**:
The secondary app window used to configure timer behavior and preferences.
_Avoid_: Main window, dashboard

**Timer Settings**:
The persisted defaults that define the shape of future **Session Cycles**.
_Avoid_: Timer state, session data

**Session Window**:
The configured duration for a **Focus Session** or **Break Session**.
_Avoid_: Preset, template

**Companion Mirror**:
A possible future iPhone surface that reflects the live **Session Cycle** from the Mac.
_Avoid_: Sync storage, shared database

**Session Notification**:
A macOS notification sent only when a **Focus Session** or **Break Session** reaches zero.
_Avoid_: Reminder, nudge, alert

**Launch at Login**:
A future setting that starts InZone automatically when the user signs in to macOS.
_Avoid_: Startup, auto-open

**Dock Presence**:
The normal macOS app visibility in the Dock and app switcher.
_Avoid_: Accessory mode, hidden app

**Wall-Clock Timer**:
A timer whose remaining time is derived from real elapsed time instead of counting timer ticks.
_Avoid_: Tick counter, decrementing timer

**Control Popover**:
The menu bar surface used to start, pause, resume, skip, reset, and inspect the active **Session Cycle**.
_Avoid_: Main window, settings

## Relationships

- A **Session Cycle** contains one or more **Focus Sessions** and **Break Sessions**
- A **Session Cycle** starts with a twenty-five-minute **Focus Session**
- A **Short Break Session** follows a completed **Focus Session** unless the next break is a **Long Break Session**
- A **Long Break Session** follows every fourth completed **Focus Session**
- **Timer Settings** use custom minute-level **Session Windows**: focus duration defaults to 25 minutes, short break to 5 minutes, long break to 15 minutes, and long break interval to 4 completed **Focus Sessions**
- User-facing **Timer Settings** do not expose seconds or presets in v1
- Only a **Focus Session** that reaches zero counts toward the next **Long Break Session**
- A **Session Boundary** requires the user to manually start the next session
- A **Menu Bar Counter** displays exactly one active **Session Timer**
- A **Menu Bar Counter** exposes a compact **Counter State** instead of full descriptive text
- A **Control Popover** provides the daily controls for the active **Session Cycle**
- A **Settings Window** configures how future **Session Timers** behave
- **Timer Settings** persist between launches
- **Timer Settings** affect future sessions, not the currently running or paused session
- Active **Session Cycle** state does not persist between launches
- A **Companion Mirror** is out of scope for v1 and does not change local **Timer Settings** storage
- A **Session Notification** is sent when a session reaches zero, not when it is skipped, paused, reset, or restored
- **Launch at Login** is out of scope for v1
- **Dock Presence** remains enabled in v1
- Session history, statistics, streaks, and task tracking are out of scope for v1
- A running **Session Timer** uses a **Wall-Clock Timer**
- Mac sleep counts as elapsed time for a running **Session Timer**
- A **Pause** preserves the current session's type and remaining time
- A **Skip** advances to the next **Session Boundary** without counting an unfinished **Focus Session** as completed
- A **Reset** cancels the active **Session Cycle**

## Example dialogue

> **Dev:** "Should the **Session Timer** keep working if the **Settings Window** is closed?"
> **Domain expert:** "Yes — the **Menu Bar Counter** is the primary surface. The window is only for configuration."

> **Dev:** "Is a **Break Session** just a paused **Focus Session**?"
> **Domain expert:** "No — pausing temporarily stops the current timer. A **Break Session** is its own timed period in the **Session Cycle**."

> **Dev:** "When a **Focus Session** ends, should the next **Short Break Session** start immediately?"
> **Domain expert:** "No — reaching a **Session Boundary** means the app waits until I explicitly start the next session."

> **Dev:** "Can the **Menu Bar Counter** just show the remaining time?"
> **Domain expert:** "No — once **Break Sessions** exist, the **Counter State** must show whether the timer is focusing, breaking, paused, or waiting."

> **Dev:** "If I reset halfway through a **Focus Session**, should that count toward the next **Long Break Session**?"
> **Domain expert:** "No — only completed **Focus Sessions** count. **Reset** cancels the **Session Cycle**."

> **Dev:** "Should users open the **Settings Window** to pause a timer?"
> **Domain expert:** "No — day-to-day controls belong in the **Control Popover**. The **Settings Window** is for configuration."

> **Dev:** "If the app quits during a **Focus Session**, should it restore that session later?"
> **Domain expert:** "No — only **Timer Settings** persist in v1. Relaunching starts idle."

> **Dev:** "Should we use SwiftData now because a future iPhone app might mirror the timer?"
> **Domain expert:** "No — **Timer Settings** are local in v1. A future **Companion Mirror** is a live-state problem, not a local database problem."

> **Dev:** "Should the app notify me if a skipped **Focus Session** would have ended?"
> **Domain expert:** "No — **Session Notifications** only happen when the active timer reaches zero."

> **Dev:** "Should **Launch at Login** be part of the first timer implementation?"
> **Domain expert:** "No — track it as a future feature after the core menu bar loop works."

> **Dev:** "Should InZone hide from the Dock because it is menu bar first?"
> **Domain expert:** "No — **Dock Presence** stays enabled in v1 so app lifecycle and settings access remain obvious."

> **Dev:** "Should the app subtract one second every time a timer fires?"
> **Domain expert:** "No — a running **Session Timer** is a **Wall-Clock Timer** so it does not drift when timer ticks are late."

> **Dev:** "If I **Skip** a **Focus Session**, does it count toward the next **Long Break Session**?"
> **Domain expert:** "No — only a **Focus Session** that reaches zero counts."

> **Dev:** "If I change the focus duration while a **Focus Session** is running, should the current countdown change?"
> **Domain expert:** "No — **Timer Settings** only apply when a future session is created."

> **Dev:** "Can I set up a 55-minute **Focus Session** followed by a 10-minute **Short Break Session**?"
> **Domain expert:** "Yes — those are custom **Session Windows** in **Timer Settings**."

## Flagged ambiguities

- "toolbar" was used to describe the visible timer location — resolved: the app uses a **Menu Bar Counter**, not a window toolbar counter.
- "pause" can mean temporarily stopping a timer or taking a break — resolved: **Pause** stops the current timer, while a **Break Session** is a separate timed period.
- "stop" was avoided because it can mean **Pause**, **Skip**, or **Reset** — use the precise action name.

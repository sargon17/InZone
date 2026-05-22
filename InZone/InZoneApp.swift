//
//  InZoneApp.swift
//  InZone
//
//  Created by Mykhaylo Tymofyeyev  on 22/05/26.
//

import SwiftUI
import UserNotifications

@main
struct InZoneApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @StateObject private var timer = SessionTimer()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(timer)
        }

        MenuBarExtra {
            ControlPopover()
                .environmentObject(timer)
        } label: {
            Text(timer.menuBarTitle)
                .monospacedDigit()
        }
        .menuBarExtraStyle(.window)

        Settings {
            SettingsView()
                .environmentObject(timer)
        }
    }
}

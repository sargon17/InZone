import Foundation

enum SessionKind: Equatable {
    case focus
    case shortBreak
    case longBreak

    var title: String {
        switch self {
        case .focus:
            "Focus"
        case .shortBreak:
            "Short Break"
        case .longBreak:
            "Long Break"
        }
    }

    var menuSymbol: String {
        switch self {
        case .focus:
            "◉"
        case .shortBreak, .longBreak:
            "☕"
        }
    }

    var boundaryTitle: String {
        switch self {
        case .focus:
            "Focus"
        case .shortBreak, .longBreak:
            "Break"
        }
    }
}

import Foundation

/// A request from a deep link (iphoneagent://) or the in-app UI, handled by the app process
/// (AppModel sets `handle`). On iOS 15 there is no AppIntents framework, so Siri and Shortcuts
/// can no longer start a run; the URL scheme and the app's own buttons still can.
enum AgentRequest {
    case runTask(String), runSaved(UUID?), status, calibrate
}

@MainActor enum AgentRequests {
    /// Returns the line to say or show.
    static var handle: ((AgentRequest) async -> String)?
    nonisolated static var unavailable: String { String(localized: "Open ESP32 Agent once, then try again.") }
}

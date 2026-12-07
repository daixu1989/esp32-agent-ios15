import CoreGraphics
import Foundation

/// The progress of a run or a demonstration recording. This used to be an ActivityKit Live Activity;
/// iOS 15 has no ActivityKit (it starts at iOS 16.1), so it is now a plain value type that the app
/// mirrors in its own UI through `LiveActivityController`.
struct AgentActivityAttributes {
    enum Phase: String, Codable, Hashable { case running, help, recording }

    struct ContentState: Codable, Hashable {
        var mood: Mood
        var step: Int       // actions done
        var limit: Int      // the step limit of a run
        var line: String    // what it does now, one line
        var finished = false
        var phase = Phase.running
        var since = Date()  // recording start, for the timer
        var label = ""      // what the character says, compact ("Thinking…", "Tapping Clock")
        var labelFull = ""  // the same, longer, for the expanded banner
        var minimalLabel: String?  // explicit phase, not inferred from the face
        var waitingSince: Date?  // elapsed timer start, for the in-app status line
        var lookX = 0.0     // where the eyes look, -1...1
        var lookY = 0.0

        var look: CGPoint { CGPoint(x: lookX, y: lookY) }
    }

    var task: String
    var runID: String
    var name: String?  // the agent's name, as the user calls it

    static func url(run: String) -> URL { URL(string: "iphoneagent://run/\(run)")! }
}

/// What the in-app controls ask the app to do.
enum AgentCommand: String {
    case stop, resume, skip, takeOver, stopRecording
}

/// Set by the app; the in-app buttons call it.
@MainActor enum AgentControl {
    static var handle: ((AgentCommand) async -> Void)?
}

import CoreGraphics
import Foundation

/// Keeps the progress of a run or a recording for the app's own UI.
///
/// This used to drive an ActivityKit Live Activity (Lock Screen + Dynamic Island). iOS 15 has no
/// ActivityKit — it starts at iOS 16.1 — so nothing can be shown while the app is in the background.
/// Every call the app makes still lands here, keeps the newest state, and is handed to `onChange` so the
/// in-app status line can render it. Keeping the same API means the agent, the recorder and the recovery
/// paths did not have to change.
@MainActor final class LiveActivityController {
    typealias State = AgentActivityAttributes.ContentState

    /// Called with the newest state after every change; nil-safe (nothing listens in a headless test).
    var onChange: ((State?) -> Void)?

    /// The newest state, `nil` before a run starts and after it ends.
    private(set) var state: State?

    func start(task: String, runID: String, limit: Int, phase: AgentActivityAttributes.Phase = .running) {
        let line = phase == .recording ? String(localized: "Do the task yourself. I'm watching.")
            : String(localized: "Reading the screen…")
        var next = State(mood: phase == .recording ? .listening : .thinking, step: 0, limit: limit,
                         line: line, phase: phase, since: Date())
        let status = phase == .recording
            ? IslandStatus(short: String(localized: "Watching you"), full: String(localized: "Watching you"),
                           look: CGPoint(x: 0, y: 0.6))
            : IslandStatus.looking
        apply(status, to: &next)
        state = next
        onChange?(next)
        DebugLog.write("Run status: started (\(phase.rawValue)) run \(runID) task \(task)")
    }

    /// Step counter, the model's words, the mood; `status` also changes what the character says.
    func update(mood: Mood, step: Int, line: String, phase: AgentActivityAttributes.Phase? = nil,
                status: IslandStatus? = nil) {
        guard var next = state else { return }
        next.mood = mood
        next.step = step
        next.line = line
        if let phase { next.phase = phase }
        if let status { apply(status, to: &next) }
        state = next
        onChange?(next)
    }

    /// What the character is doing now: looking / thinking or a gesture.
    func show(_ status: IslandStatus, mood: Mood? = nil) {
        guard var next = state, !next.finished else { return }
        apply(status, to: &next)
        if let mood { next.mood = mood }
        state = next
        onChange?(next)
    }

    /// Records the outcome for a moment and clears the state.
    func end(_ outcome: (mood: Mood, line: String)?) {
        guard var next = state else { return }
        if let outcome {
            next.mood = outcome.mood
            next.line = outcome.line
            if next.phase != .recording { apply(.ended(outcome.mood), to: &next) }
        }
        next.finished = true
        next.waitingSince = nil
        onChange?(next)
        state = nil
        DebugLog.write("Run status: ended" + (outcome.map { " (\($0.mood.rawValue))" } ?? ""))
    }

    private func apply(_ status: IslandStatus, to state: inout State) {
        if status.waits {
            if state.label != status.short || state.waitingSince == nil { state.waitingSince = Date() }
        } else {
            state.waitingSince = nil
        }
        state.minimalLabel = status.minimal ?? status.short
        state.label = status.short
        state.labelFull = status.full
        if let look = status.look {
            state.lookX = look.x
            state.lookY = look.y
        }
    }
}

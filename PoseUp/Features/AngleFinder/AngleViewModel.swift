import Observation
import Foundation

@Observable
final class AngleViewModel {
    static let angles = ["Straight on", "Turn left", "Turn right"]
    var scores: [String: Float] = [:]
    var busy = Set<String>()
    var error: String?
    var best: String? {
        Self.angles.filter { scores[$0] != nil }.max { scores[$0, default: 0] < scores[$1, default: 0] }
    }

    func analyze(_ data: Data?, angle: String) async {
        guard busy.insert(angle).inserted else { return }
        defer { busy.remove(angle) }
        error = nil
        guard let data else {
            error = "This photo could not be opened."
            return
        }
        guard let quality = await Task.detached(priority: .userInitiated, operation: { PortraitAnalysis.faceQuality(data) }).value else {
            error = "Choose a portrait with one clearly visible face."
            return
        }
        scores[angle] = quality
    }
}


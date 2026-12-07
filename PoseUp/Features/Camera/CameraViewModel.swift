import AVFoundation
import Speech
import SwiftUI

@Observable
final class CameraViewModel {
    let service: any CameraCapturing
    private(set) var lens: CameraLens
    private(set) var permissionDenied = false
    private(set) var mirrored = false
    private(set) var supportsMirroring = false
    private var mirrorSettings = CameraMirroring()
    private(set) var target: Pose?
    private let selectedPose: Pose?
    private(set) var trackedBodies: [TrackedPose] = []
    private(set) var liveCue = LivePoseCoach.Cue.searching
    var previewSize = CGSize.zero
    private var pendingCue: LivePoseCoach.Cue?
    private var pendingFrames = 0
    private var trackingFrames = 0
    private var sessionGeneration = 0
    private(set) var photoReference: TrackedPose?
    private var referenceTask: Task<Void, Never>?
    private var referenceCache: [String: TrackedPose] = [:]
    private static let suggestions: [(Pose, TrackedPose)] = Pose.library
        .filter { $0.category != .together && $0.category != .selfie && $0.category != .mirror }
        .map { ($0, LivePoseCoach.reference($0.stance)) }

    init(lens: CameraLens, pose: Pose?, service: any CameraCapturing) {
        self.lens = lens
        self.selectedPose = pose
        self.target = pose
        self.service = service
    }
    private let speaker = AVSpeechSynthesizer()
    private let engine = AVAudioEngine()
    private var speechRequest: SFSpeechAudioBufferRecognitionRequest?
    private var recognition: SFSpeechRecognitionTask?
    private var speechActive = false
    private var lastSpoken = Date.distantPast
    private var spokenCue = ""
    var ready = false
    var guides = true
    var showsTargetGuide = true
    var softLight = false
    var coaching = true
    var timer = 0
    var series = false
    var countdown: Int?
    var busy = false
    var switching = false
    var error: String?
    private var shotTask: Task<Void, Never>?
    private var previousBrightness: CGFloat?

    func prepare() async { await selectLens(lens) }

    func toggleMirror() async {
        guard ready, supportsMirroring, !busy, !switching else { return }
        await selectLens(lens, mirrorOverride: !mirrored)
    }

    func selectLens(_ requested: CameraLens, mirrorOverride: Bool? = nil) async {
        guard !busy, !switching else { return }
        error = nil
        permissionDenied = false
        switching = true
        defer { switching = false }
        guard service.hasLens(requested) else {
            if !ready { lens = requested }
            error = "\(requested.title) is unavailable on this device."
            return
        }
        guard await service.requestAccess() else {
            guard !Task.isCancelled else { return }
            permissionDenied = true
            ready = false
            error = "Allow camera access in Settings to take photos."
            return
        }
        guard !Task.isCancelled else { return }
        if requested == .rear && softLight { toggleLight() }
        var requestedMirroring = mirrorSettings
        if let mirrorOverride {
            requestedMirroring[requested] = mirrorOverride
            trackedBodies = []
            liveCue = .searching
            pendingCue = nil
            pendingFrames = 0
        } else {
            resetTracking()
        }
        sessionGeneration += 1
        let generation = sessionGeneration
        let actual = await service.start(lens: requested, mirroring: requestedMirroring, closeUp: selectedPose?.category == .selfie) { [weak self] frame in
            Task { @MainActor [weak self] in
                guard let self, self.sessionGeneration == generation else { return }
                self.receive(frame)
            }
        }
        guard !Task.isCancelled else { service.stop(); return }
        lens = actual?.lens ?? requested
        mirrored = actual?.mirrored ?? false
        supportsMirroring = actual?.supportsMirroring ?? false
        if let mirrorOverride, actual?.lens == requested, supportsMirroring {
            mirrorSettings[requested] = mirrorOverride
        }
        ready = actual != nil
        if ready && mirrorOverride == nil { updateReference() }
        if actual?.lens != requested { error = "\(requested.title) is unavailable on this device." }
        else if mirrorOverride != nil && !supportsMirroring { error = "Picture mirroring is unavailable on this camera." }
    }

    func resetTracking() {
        target = selectedPose
        referenceTask?.cancel()
        referenceTask = nil
        photoReference = nil
        trackedBodies = []
        liveCue = .searching
        pendingCue = nil
        pendingFrames = 0
        trackingFrames = 0
    }

    private func receive(_ frame: PoseFrame) {
        guard ready, !switching, previewSize != .zero else { return }
        let bodies = frame.projected(into: previewSize)
        trackedBodies = bodies

        if target == nil, bodies.count == 1,
           LivePoseCoach.cue(bodies: bodies, preview: previewSize, target: nil, closeUp: false, group: false) == .steady {
            trackingFrames += 1
            if trackingFrames >= 3 {
                target = LivePoseCoach.nearest(to: bodies[0], candidates: Self.suggestions)
                if let target {
                    updateReference()
                    if coaching, !busy { speak("Try \(target.title).") }
                }
            }
        } else {
            trackingFrames = 0
        }
        let next = LivePoseCoach.cue(bodies: bodies, preview: previewSize,
                                    target: photoReference ?? target.map { LivePoseCoach.reference($0.stance) },
                                    closeUp: target?.category == .selfie, group: target?.category == .together)
        if pendingCue == next { pendingFrames += 1 }
        else { pendingCue = next; pendingFrames = 1 }
        if pendingFrames >= 3 { liveCue = next }

        guard coaching, !busy, spokenCue != liveCue.text,
              Date().timeIntervalSince(lastSpoken) > 4 else { return }
        speak(liveCue.text)
    }

    private func updateReference() {
        guard let target, target.category != .together, target.category != .selfie else { return }
        if let cached = referenceCache[target.id] {
            photoReference = cached
            return
        }

        guard let artwork = target.art, let image = UIImage(named: artwork)?.cgImage else { return }
        let targetID = target.id
        referenceTask = Task { [weak self] in
            let result = await Task.detached(priority: .utility) { VisionPoseDetector.reference(from: image) }.value
            guard let self, !Task.isCancelled, self.target?.id == targetID, let result else { return }
            self.referenceCache[targetID] = result
            self.photoReference = result
            self.pendingCue = nil
            self.pendingFrames = 0
        }
    }

    func speak(_ text: String) {
        spokenCue = text
        lastSpoken = .now
        let phrase = AVSpeechUtterance(string: text)
        phrase.rate = 0.48
        speaker.speak(phrase)
    }

    func toggleCoaching() {
        coaching.toggle()
        if !coaching { speaker.stopSpeaking(at: .immediate) }
    }

    func toggleLight() {
        guard let screen = UIApplication.shared.connectedScenes.compactMap({ $0 as? UIWindowScene }).first(where: { $0.activationState == .foregroundActive })?.screen else { return }
        softLight.toggle()
        if softLight {
            previousBrightness = screen.brightness
            screen.brightness = 1
        } else if let previousBrightness {
            screen.brightness = previousBrightness
            self.previousBrightness = nil
        }
    }

    func take(onCapture: @escaping (Data) -> Void) {
        if busy { shotTask?.cancel(); return }
        guard ready, !switching else { return }
        busy = true
        speaker.stopSpeaking(at: .immediate)
        shotTask = Task {
            defer { busy = false; countdown = nil; shotTask = nil }
            for shot in 0..<(series ? 5 : 1) {
                let wait = shot == 0 ? (series ? max(3, timer) : timer) : 2
                for remaining in (0..<wait).reversed() {
                    countdown = remaining + 1
                    do { try await Task.sleep(for: .seconds(1)) } catch { return }
                }
                countdown = nil
                guard !Task.isCancelled else { return }
                guard let data = await service.capture() else { error = "The photo could not be captured."; return }
                if !Task.isCancelled { onCapture(data) }
            }
        }
    }

    func toggleVoiceCommands() async {
        if speechActive { stopVoiceCommands(); return }
        let permission = await withCheckedContinuation { continuation in
            SFSpeechRecognizer.requestAuthorization { continuation.resume(returning: $0) }
        }
        guard permission == .authorized, await AVAudioApplication.requestRecordPermission() else {
            error = "Allow microphone and speech recognition access for voice commands."
            return
        }
        guard let recognizer = SFSpeechRecognizer(locale: Locale(identifier: "en-US")),
              recognizer.isAvailable, recognizer.supportsOnDeviceRecognition else {
            error = "On-device English speech recognition is unavailable."
            return
        }
        guard !Task.isCancelled, ready, !speechActive else { return }
        do {
            try AVAudioSession.sharedInstance().setCategory(.playAndRecord, mode: .default, options: [.defaultToSpeaker])
            try AVAudioSession.sharedInstance().setActive(true)
            let request = SFSpeechAudioBufferRecognitionRequest()
            request.requiresOnDeviceRecognition = true
            request.shouldReportPartialResults = true
            let input = engine.inputNode
            let format = input.outputFormat(forBus: 0)
            guard format.sampleRate > 0 else { error = "The microphone is unavailable."; stopVoiceCommands(); return }
            input.installTap(onBus: 0, bufferSize: 1024, format: format) { buffer, _ in request.append(buffer) }
            speechRequest = request
            engine.prepare()
            try engine.start()
            speechActive = true
            recognition = recognizer.recognitionTask(with: request) { [weak self] result, error in
                let text = result?.bestTranscription.formattedString.lowercased()
                let finished = error != nil || result?.isFinal == true
                Task { @MainActor in
                    guard let self, self.speechActive, self.speechRequest === request else { return }
                    if self.coaching && text?.hasSuffix("pause coaching") == true {
                        self.toggleCoaching()
                    } else if !self.coaching && text?.hasSuffix("resume coaching") == true {
                        self.toggleCoaching()
                    }
                    if finished { self.stopVoiceCommands() }
                }
            }
        } catch {
            stopVoiceCommands()
            self.error = "Voice commands could not start."
        }
    }

    var listensForCommands: Bool { speechActive }

    private func stopVoiceCommands() {
        let hadTap = speechRequest != nil
        speechActive = false
        recognition?.cancel()
        recognition = nil
        speechRequest?.endAudio()
        speechRequest = nil
        if hadTap {
            engine.stop()
            engine.inputNode.removeTap(onBus: 0)
        }
        try? AVAudioSession.sharedInstance().setActive(false, options: [.notifyOthersOnDeactivation])
    }

    func stop() {
        sessionGeneration += 1
        resetTracking()
        shotTask?.cancel()
        speaker.stopSpeaking(at: .immediate)
        if speechActive { stopVoiceCommands() }
        if softLight { toggleLight() }
        ready = false
        service.stop()
    }
}


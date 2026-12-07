import AVFoundation

nonisolated protocol CameraCapturing {
    var session: AVCaptureSession { get }
    func hasLens(_ lens: CameraLens) -> Bool
    func requestAccess() async -> Bool
    func start(lens: CameraLens, mirroring: CameraMirroring, closeUp: Bool, onFrame: @escaping @Sendable (PoseFrame) -> Void) async -> CameraConfiguration?
    func stop()
    func capture() async -> Data?
}

// Capture configuration and mutable delegate state are confined to the serial capture queue.
nonisolated final class CaptureService: NSObject, AVCaptureVideoDataOutputSampleBufferDelegate, CameraCapturing, @unchecked Sendable {
    let session = AVCaptureSession()
    private let queue = DispatchQueue(label: "poseup.capture")
    private let analysisQueue = DispatchQueue(label: "poseup.pose-detection", qos: .userInitiated)
    private let output = AVCapturePhotoOutput()
    private let video = AVCaptureVideoDataOutput()
    private var input: AVCaptureDeviceInput?
    private var captures: [Int64: PhotoDelegate] = [:]
    // Only analysisQueue reads or writes these properties.
    private var lastAnalysis = 0.0
    private var includeFace = false
    private var deliverFrame: (@Sendable (PoseFrame) -> Void)?

    func hasLens(_ lens: CameraLens) -> Bool {
        AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: lens == .front ? .front : .back) != nil
    }

    func requestAccess() async -> Bool { await AVCaptureDevice.requestAccess(for: .video) }

    func start(lens: CameraLens, mirroring: CameraMirroring, closeUp: Bool, onFrame: @escaping @Sendable (PoseFrame) -> Void) async -> CameraConfiguration? {
        await withCheckedContinuation { continuation in
            queue.async {
                self.analysisQueue.sync {
                    self.lastAnalysis = 0
                    self.includeFace = closeUp
                    self.deliverFrame = onFrame
                }
                self.session.beginConfiguration()
                self.session.sessionPreset = .photo
                let position: AVCaptureDevice.Position = lens == .front ? .front : .back
                if self.input?.device.position != position,
                   let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: position),
                   let candidate = try? AVCaptureDeviceInput(device: device) {
                    let previous = self.input
                    if let previous { self.session.removeInput(previous) }
                    if self.session.canAddInput(candidate) {
                        self.session.addInput(candidate)
                        self.input = candidate
                    } else if let previous, self.session.canAddInput(previous) {
                        self.session.addInput(previous)
                        self.input = previous
                    } else {
                        self.input = nil
                    }
                }
                if !self.session.outputs.contains(self.output), self.session.canAddOutput(self.output) {
                    self.session.addOutput(self.output)
                }
                if !self.session.outputs.contains(self.video), self.session.canAddOutput(self.video) {
                    self.video.alwaysDiscardsLateVideoFrames = true
                    self.video.setSampleBufferDelegate(self, queue: self.analysisQueue)
                    self.session.addOutput(self.video)
                }
                let connections = [self.video.connection(with: .video), self.output.connection(with: .video)].compactMap { $0 }
                let actualLens: CameraLens = self.input?.device.position == .front ? .front : .rear
                let supportsMirroring = connections.count == 2 && connections.allSatisfy(\.isVideoMirroringSupported)
                let mirrored = supportsMirroring && mirroring[actualLens]
                for connection in connections {
                    if connection.isVideoRotationAngleSupported(90) { connection.videoRotationAngle = 90 }
                    if connection.isVideoMirroringSupported {
                        connection.automaticallyAdjustsVideoMirroring = false
                        connection.isVideoMirrored = mirrored
                    }
                }
                self.session.commitConfiguration()
                let ready = self.input != nil && self.session.outputs.contains(self.output)
                if ready && !self.session.isRunning { self.session.startRunning() }
                let current = ready ? CameraConfiguration(lens: actualLens, mirrored: mirrored, supportsMirroring: supportsMirroring) : nil
                continuation.resume(returning: current)
            }
        }
    }

    func stop() {
        queue.async {
            if self.session.isRunning { self.session.stopRunning() }
            self.analysisQueue.async { self.deliverFrame = nil }
        }
    }

    func capture() async -> Data? {
        await withCheckedContinuation { continuation in
            queue.async {
                guard self.session.isRunning, self.output.connection(with: .video)?.isActive == true else {
                    continuation.resume(returning: nil)
                    return
                }
                let settings = AVCapturePhotoSettings()
                let id = settings.uniqueID
                let delegate = PhotoDelegate { data in
                    continuation.resume(returning: data)
                    self.queue.async { self.captures[id] = nil }
                }
                self.captures[id] = delegate
                self.output.capturePhoto(with: settings, delegate: delegate)
            }
        }
    }

    func captureOutput(_ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer, from connection: AVCaptureConnection) {
        let now = ProcessInfo.processInfo.systemUptime
        guard now - lastAnalysis >= 0.16, let deliverFrame else { return }
        lastAnalysis = now
        if let frame = VisionPoseDetector.frame(from: sampleBuffer, includeFace: includeFace) {
            deliverFrame(frame)
        } else {
            deliverFrame(PoseFrame(bodies: [], imageSize: .zero))
        }
    }
}

nonisolated private final class PhotoDelegate: NSObject, AVCapturePhotoCaptureDelegate {
    private let completion: @Sendable (Data?) -> Void
    private var data: Data?

    init(completion: @escaping @Sendable (Data?) -> Void) { self.completion = completion }

    func photoOutput(_ output: AVCapturePhotoOutput, didFinishProcessingPhoto photo: AVCapturePhoto, error: Error?) {
        data = error == nil ? photo.fileDataRepresentation() : nil
    }

    func photoOutput(_ output: AVCapturePhotoOutput, didFinishCaptureFor resolvedSettings: AVCaptureResolvedPhotoSettings, error: Error?) {
        completion(error == nil ? data : nil)
    }
}


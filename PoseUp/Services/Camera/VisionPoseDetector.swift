import CoreMedia
import Vision

nonisolated enum VisionPoseDetector {
    static func frame(from buffer: CMSampleBuffer, includeFace: Bool) -> PoseFrame? {
        guard let image = CMSampleBufferGetImageBuffer(buffer) else { return nil }
        let request = VNDetectHumanBodyPoseRequest()
        let observer = VNImageRequestHandler(cvPixelBuffer: image, orientation: .up)
        let faceRequest = VNDetectFaceRectanglesRequest()
        let requests: [VNRequest] = includeFace ? [faceRequest] : [request]
        guard (try? observer.perform(requests)) != nil else { return nil }
        let size = CGSize(width: CVPixelBufferGetWidth(image), height: CVPixelBufferGetHeight(image))
        if includeFace {
            let faces = (faceRequest.results ?? []).map { face in
                TrackedPose(joints: [.head: CGPoint(x: face.boundingBox.midX, y: 1 - face.boundingBox.midY)])
            }
            return PoseFrame(bodies: faces, imageSize: size)
        }
        return PoseFrame(bodies: trackedBodies(in: request), imageSize: size)
    }

    static func reference(from image: CGImage) -> TrackedPose? {
        let request = VNDetectHumanBodyPoseRequest()
        let handler = VNImageRequestHandler(cgImage: image, orientation: .up)
        guard (try? handler.perform([request])) != nil else { return nil }
        let bodies = trackedBodies(in: request)
        guard bodies.count == 1, let body = bodies.first, body.torso != nil,
              BodyJoint.segments.joined().allSatisfy({ $0 == .head || $0 == .neck || body.joints[$0] != nil }) else {
            return nil
        }

        let aspect = CGFloat(image.width) / CGFloat(image.height)
        return TrackedPose(joints: body.screenOrdered().joints.mapValues { CGPoint(x: $0.x * aspect, y: $0.y) })
    }

    private static func trackedBodies(in request: VNDetectHumanBodyPoseRequest) -> [TrackedPose] {
        (request.results ?? []).compactMap { observation in
            guard let points = try? observation.recognizedPoints(.all) else { return nil }
            var joints: [BodyJoint: CGPoint] = [:]
            for (joint, name) in names {
                guard let point = points[name], point.confidence >= 0.38 else { continue }
                joints[joint] = CGPoint(x: point.location.x, y: 1 - point.location.y)
            }
            guard joints.count >= 3 else { return nil }
            return TrackedPose(joints: joints)
        }
    }

    private static let names: [BodyJoint: VNHumanBodyPoseObservation.JointName] = [
        .head: .nose, .neck: .neck, .leftShoulder: .leftShoulder, .rightShoulder: .rightShoulder,
        .leftElbow: .leftElbow, .rightElbow: .rightElbow, .leftWrist: .leftWrist, .rightWrist: .rightWrist,
        .leftHip: .leftHip, .rightHip: .rightHip, .leftKnee: .leftKnee, .rightKnee: .rightKnee,
        .leftAnkle: .leftAnkle, .rightAnkle: .rightAnkle
    ]
}

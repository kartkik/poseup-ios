import Vision

nonisolated enum PortraitAnalysis {
    static func quality(_ data: Data) -> (score: Double, hasFace: Bool) {
        let faces = VNDetectFaceCaptureQualityRequest()
        let aesthetic = VNCalculateImageAestheticsScoresRequest()
        let handler = VNImageRequestHandler(data: data, options: [:])
        try? handler.perform([faces])
        try? handler.perform([aesthetic])
        let portrait = faces.results?.compactMap(\.faceCaptureQuality).max().map(Double.init)
        let overall = aesthetic.results?.first.map { (Double($0.overallScore) + 1) / 2 } ?? 0.5
        return (portrait.map { $0 * 0.65 + overall * 0.35 } ?? overall, portrait != nil)
    }

    static func faceQuality(_ data: Data) -> Float? {
        let request = VNDetectFaceCaptureQualityRequest()
        try? VNImageRequestHandler(data: data, options: [:]).perform([request])
        return request.results?.max(by: { $0.boundingBox.width < $1.boundingBox.width })?.faceCaptureQuality
    }
}


import CoreImage
import Foundation

nonisolated enum PhotoLook: String, CaseIterable, Identifiable, Sendable {
    case original = "Original", daylight = "Daylight", velvet = "Velvet", film = "Film", monochrome = "Mono"
    var id: Self { self }

    var filter: String? {
        switch self {
        case .original: nil
        case .daylight: "CIPhotoEffectProcess"
        case .velvet: "CIPhotoEffectFade"
        case .film: "CIPhotoEffectInstant"
        case .monochrome: "CIPhotoEffectNoir"
        }
    }
}

nonisolated enum EditorCrop: String, CaseIterable, Identifiable, Sendable {
    case original = "Original", square = "1:1", portrait = "4:5", story = "9:16", wide = "16:9", classic = "3:4"
    var id: Self { self }
    var ratio: CGFloat? {
        switch self {
        case .original: nil
        case .square: 1
        case .portrait: 4.0 / 5
        case .story: 9.0 / 16
        case .wide: 16.0 / 9
        case .classic: 3.0 / 4
        }
    }
}

nonisolated struct EditRecipe: Equatable, Sendable {
    var look = PhotoLook.original
    var intensity = 1.0
    var exposure = 0.0
    var contrast = 1.0
    var saturation = 1.0
    var shadows = 0.0
    var highlights = 1.0
    var warmth = 0.0
    var straighten = 0.0
    var turns = 0
    var flipped = false
    var crop = EditorCrop.original
}

nonisolated enum EditorRenderer {
    static func render(_ source: CIImage, recipe: EditRecipe) -> CIImage {
        var image = source.oriented([.up, .right, .down, .left][recipe.turns])
        if recipe.flipped { image = image.oriented(.upMirrored) }
        if recipe.straighten != 0 && min(image.extent.width, image.extent.height) > 0 {
            let extent = image.extent
            let angle = recipe.straighten * .pi / 180
            let sin = abs(sin(angle))
            let cos = abs(cos(angle))
            let zoom = max(cos + sin * extent.height / extent.width, cos + sin * extent.width / extent.height)
            let transform = CGAffineTransform(translationX: -extent.midX, y: -extent.midY)
                .concatenating(CGAffineTransform(rotationAngle: angle))
                .concatenating(CGAffineTransform(scaleX: zoom, y: zoom))
                .concatenating(CGAffineTransform(translationX: extent.midX, y: extent.midY))
            image = image.transformed(by: transform).cropped(to: extent)
        }
        if let ratio = recipe.crop.ratio {
            let extent = image.extent
            let width = min(extent.width, extent.height * ratio)
            let height = min(extent.height, extent.width / ratio)
            image = image.cropped(to: CGRect(x: extent.midX - width / 2, y: extent.midY - height / 2,
                                               width: width, height: height).integral.intersection(extent))
        }

        if let filter = recipe.look.filter, recipe.intensity > 0 {
            let filtered = image.applyingFilter(filter)
            if recipe.intensity >= 1 {
                image = filtered
            } else {
                image = image.applyingFilter("CIDissolveTransition", parameters: [
                    kCIInputTargetImageKey: filtered, kCIInputTimeKey: recipe.intensity
                ]).cropped(to: image.extent)
            }
        }

        let exposed = image.applyingFilter("CIExposureAdjust", parameters: [kCIInputEVKey: recipe.exposure])
        let color = exposed.applyingFilter("CIColorControls", parameters: [
            kCIInputContrastKey: recipe.contrast, kCIInputSaturationKey: recipe.saturation
        ])
        let adjustsTone = recipe.shadows != 0 || recipe.highlights != 1
        let tonal = adjustsTone ? color.applyingFilter("CIHighlightShadowAdjust", parameters: [
            "inputShadowAmount": recipe.shadows, "inputHighlightAmount": recipe.highlights
        ]) : color
        guard recipe.warmth != 0 else { return tonal }
        return tonal.applyingFilter("CITemperatureAndTint", parameters: [
            "inputNeutral": CIVector(x: 6500, y: 0),
            "inputTargetNeutral": CIVector(x: 6500 + recipe.warmth * 2000, y: 0)
        ])
    }

    static func jpeg(_ data: Data, recipe: EditRecipe) -> Data? {
        guard let input = CIImage(data: data, options: [.applyOrientationProperty: true]),
              let space = CGColorSpace(name: CGColorSpace.sRGB) else { return nil }
        return CIContext().jpegRepresentation(of: render(input, recipe: recipe), colorSpace: space, options: [:])
    }
}


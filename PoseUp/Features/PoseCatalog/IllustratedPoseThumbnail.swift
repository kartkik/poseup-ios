import SwiftUI

struct IllustratedPoseThumbnail: View {
    let pose: Pose

    var body: some View {
        let hue = pose.batch?.thumbnailTone ?? 0.95
        let backdrop = Color(hue: hue, saturation: 0.18, brightness: 0.96)
        let shadow = Color(hue: hue, saturation: 0.38, brightness: 0.69)
        let fabric = Color(hue: hue, saturation: 0.52, brightness: 0.37)
        let skin = Color(hue: 0.08, saturation: 0.33, brightness: 0.77)
        Canvas { context, size in
            let width = min(size.width * 0.88, size.height * 0.74)
            let height = size.height * 0.86
            let origin = CGPoint(x: (size.width - width) / 2, y: size.height * 0.065)
            let points = pose.stance.map { CGPoint(x: origin.x + $0.x * width, y: origin.y + $0.y * height) }
            let head = points[0]
            let headWidth = width * (pose.category == .selfie ? 0.33 : 0.135)
            let headHeight = headWidth * 1.20
            let headRect = CGRect(x: head.x - headWidth / 2, y: head.y - headHeight * 0.75,
                                  width: headWidth, height: headHeight)
            let floor = size.height * 0.91

            let halo = CGRect(x: size.width * 0.14, y: size.height * 0.09,
                              width: size.width * 0.72, height: size.height * 0.75)
            context.fill(Path(roundedRect: halo, cornerRadius: size.width * 0.35), with: .color(.white.opacity(0.34)))
            let ground = CGRect(x: size.width * 0.19, y: floor - 2, width: size.width * 0.62, height: 6)
            context.fill(Path(ellipseIn: ground), with: .color(shadow.opacity(0.29)))

            if pose.category == .seated {
                let seat = CGRect(x: min(points[8].x, points[11].x) - width * 0.16,
                                  y: max(points[8].y, points[11].y) + height * 0.05,
                                  width: width * 0.55, height: floor - max(points[8].y, points[11].y))
                context.fill(Path(roundedRect: seat, cornerRadius: 3), with: .color(shadow.opacity(0.62)))
            }

            func line(_ indices: [Int], color: Color, thickness: CGFloat) {
                var path = Path()
                path.move(to: points[indices[0]])
                for index in indices.dropFirst() { path.addLine(to: points[index]) }
                context.stroke(path, with: .color(color), style: StrokeStyle(lineWidth: thickness, lineCap: .round, lineJoin: .round))
            }

            if pose.category != .selfie {
                line([8, 9, 10], color: fabric, thickness: width * 0.11)
                line([11, 12, 13], color: fabric.opacity(0.84), thickness: width * 0.11)
            }
            line([2, 3, 4], color: skin, thickness: width * 0.065)
            line([5, 6, 7], color: skin, thickness: width * 0.065)
            var top = Path()
            top.move(to: points[2])
            for index in [1, 5, 11, 8] { top.addLine(to: points[index]) }
            top.closeSubpath()
            context.fill(top, with: .color(fabric))
            line([2, 3], color: fabric, thickness: width * 0.074)
            line([5, 6], color: fabric, thickness: width * 0.074)
            line([0, 1], color: skin, thickness: width * 0.07)
            context.fill(Path(ellipseIn: headRect), with: .color(skin))
            let hair = CGRect(x: headRect.minX - 1, y: headRect.minY - 1,
                              width: headRect.width * 1.02, height: headRect.height * 0.43)
            context.fill(Path(roundedRect: hair, cornerRadius: headWidth * 0.33), with: .color(fabric))
        }
        .background(backdrop)
        .accessibilityHidden(true)
    }
}

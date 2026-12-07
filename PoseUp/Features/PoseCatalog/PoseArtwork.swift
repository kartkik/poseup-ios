import SwiftUI

struct PoseArtwork: View {
    let pose: Pose
    var alignment: Alignment = .center
    var body: some View {
        GeometryReader { geometry in
            if let name = pose.art, let photo = UIImage(named: name) {
                if name.hasPrefix("Pose-") {
                    reference(photo, size: geometry.size)
                } else {
                    Image(uiImage: photo).resizable().scaledToFill()
                        .frame(width: geometry.size.width, height: geometry.size.height, alignment: alignment)
                }
            } else if pose.batch != nil {
                IllustratedPoseThumbnail(pose: pose)
            } else {
                ZStack {
                    LinearGradient(colors: [Studio.rose, Studio.ink.opacity(0.55)], startPoint: .topLeading, endPoint: .bottomTrailing)
                    PoseGuide(pose: pose).foregroundStyle(Studio.paper).padding(12)
                }
            }
        }.clipped().accessibilityHidden(true)
    }

    private func reference(_ photo: UIImage, size: CGSize) -> some View {
        ZStack {
            Image(uiImage: photo)
                .resizable().scaledToFill()
                .frame(width: size.width, height: size.height)
                .blur(radius: 24)
            Image(uiImage: photo)
                .resizable().scaledToFit()
                .frame(width: size.width, height: size.height)
        }
        .frame(width: size.width, height: size.height)
        .clipped()
    }
}

struct PoseGuide: View {
    let pose: Pose
    var body: some View {
        Canvas { context, size in
            let width = min(size.width, size.height * 0.66)
            let offset = (size.width - width) / 2
            let points = pose.stance.map { CGPoint(x: offset + $0.x * width, y: $0.y * size.height) }
            let chains = [[0,1,2,3,4], [1,5,6,7], [2,5,11,8,2], [8,9,10], [11,12,13]]
            var path = Path()
            for chain in chains {
                path.move(to: points[chain[0]])
                for index in chain.dropFirst() { path.addLine(to: points[index]) }
            }
            let radius = width * (pose.category == .selfie ? 0.17 : 0.095)
            path.addEllipse(in: CGRect(x: points[0].x - radius, y: points[0].y - radius * 1.8, width: radius * 2, height: radius * 2.25))
            if pose.category == .together {
                let second = CGAffineTransform(translationX: width * 0.27, y: -size.height * 0.015)
                let first = path
                path.addPath(first, transform: second)
            }
            context.stroke(path, with: .foreground, style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round, dash: [5, 4]))
        }.accessibilityHidden(true)
    }
}

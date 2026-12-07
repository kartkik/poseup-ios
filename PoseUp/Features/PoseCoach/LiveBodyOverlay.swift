import SwiftUI

struct LiveBodyOverlay: View {
    let bodies: [TrackedPose]
    let aligned: Bool
    var isTarget = false

    var body: some View {
        Canvas { context, _ in
            let color: Color = isTarget ? .yellow : aligned ? .mint : .white
            let dash: [CGFloat] = isTarget ? [7, 5] : []
            for body in bodies {
                var trace = Path()
                for segment in BodyJoint.segments {
                    var from: CGPoint?
                    for joint in segment {
                        defer { from = body.joints[joint] }
                        guard let start = from, let end = body.joints[joint] else { continue }
                        trace.move(to: start)
                        trace.addLine(to: end)
                    }
                }
                context.stroke(trace, with: .color(.black.opacity(0.7)), style: StrokeStyle(lineWidth: 5, lineCap: .round, dash: dash))
                context.stroke(trace, with: .color(color.opacity(0.9)), style: StrokeStyle(lineWidth: 2, lineCap: .round, dash: dash))
                if !isTarget {
                    for point in body.joints.values {
                        let marker = CGRect(x: point.x - 3, y: point.y - 3, width: 6, height: 6)
                        context.fill(Path(ellipseIn: marker), with: .color(color))
                    }
                }
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

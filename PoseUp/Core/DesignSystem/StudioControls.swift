import SwiftUI

struct StudioPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .opacity(configuration.isPressed ? 0.70 : 1)
    }
}

struct StudioButton: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.font(.headline)
            .padding(.horizontal, 20).padding(.vertical, 14)
            .foregroundStyle(Studio.paper)
            .frame(minHeight: 44)
            .background(Studio.ink.opacity(configuration.isPressed ? 0.75 : 1), in: Capsule())
            .contentShape(Capsule())
    }
}

struct CameraLaunchCard: View {
    let title: String
    let subtitle: String
    let icon: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 15) {
                Image(systemName: icon).font(.title2).frame(width: 42)
                VStack(alignment: .leading, spacing: 5) {
                    Text(title).font(.headline)
                    Text(subtitle).font(.subheadline)
                }
                Spacer(minLength: 5)
                Image(systemName: "chevron.right").font(.caption.bold())
            }.padding(17).frame(maxWidth: .infinity, alignment: .leading)
                .background(Studio.rose.opacity(0.65), in: .rect(cornerRadius: 18))
                .contentShape(.rect(cornerRadius: 18))
        }.buttonStyle(StudioPressStyle())
    }
}


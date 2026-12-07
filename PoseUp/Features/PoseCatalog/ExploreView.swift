import SwiftUI

struct ExploreView: View {
    let studio: StudioViewModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Make it\nyour shot.").font(.system(size: 62, weight: .regular, design: .serif))
                        .tracking(-3).lineSpacing(-7).accessibilityAddTraits(.isHeader)
                    Text("Find a pose. Feel at home in the frame.").font(.subheadline)
                }
                Button {
                    studio.selectedPose = Pose.library[0]
                } label: {
                    ZStack(alignment: .bottomLeading) {
                        PoseArtwork(pose: Pose.library[0], alignment: .top)
                        LinearGradient(colors: [.black.opacity(0.75), .clear], startPoint: .bottom, endPoint: .center)
                        HStack(alignment: .bottom) {
                            VStack(alignment: .leading, spacing: 6) {
                                Text("FEATURED POSE").font(.caption2.weight(.bold)).tracking(2)
                                Text("The wall lean").font(.system(size: 34, design: .serif))
                            }
                            Spacer()
                            Image(systemName: "arrow.up.right")
                                .frame(width: 46, height: 46).background(.white.opacity(0.22), in: Circle())
                        }.foregroundStyle(.white).padding(18)
                    }.frame(height: 310).clipShape(.rect(cornerRadius: 24))
                }.buttonStyle(.plain)
                HStack {
                    Text("For you").font(.system(size: 31, design: .serif)).accessibilityAddTraits(.isHeader)
                    Spacer()
                    Button("View all") {
                        studio.tab = .poses
                        studio.onlySaved = false
                        studio.category = nil
                        studio.batchFilter = nil
                        studio.search = ""
                    }.frame(minHeight: 44)
                        .font(.subheadline.weight(.semibold))
                }
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(studio.recommendations) { pose in
                            PoseCard(pose: pose, height: 176) { studio.selectedPose = pose }.frame(width: 150)
                        }
                    }
                }
                VStack(alignment: .leading, spacing: 8) {
                    Label("Today’s tip", systemImage: "sun.max").font(.caption.weight(.bold))
                    Text(studio.tip).font(.system(size: 23, design: .serif))
                }.frame(maxWidth: .infinity, alignment: .leading)
                    .padding(18).background(Studio.rose, in: .rect(cornerRadius: 18))
            }.padding(22)
        }
    }
}

import SwiftUI

struct PoseLibraryView: View {
    let studio: StudioViewModel

    var body: some View {
        @Bindable var studio = studio
        let poses = studio.poses
        return ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Text("Pose library").font(.system(size: 46, design: .serif)).accessibilityAddTraits(.isHeader)
                TextField("Search poses", text: $studio.search)
                    .padding(13).background(.white.opacity(0.6), in: Capsule())
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack {
                        chip("All", selected: studio.category == nil && !studio.onlySaved) {
                            studio.category = nil; studio.onlySaved = false
                        }
                        chip("Saved", selected: studio.onlySaved) {
                            studio.category = nil; studio.onlySaved = true
                        }
                        ForEach(PoseCategory.allCases) { category in
                            chip(category.rawValue, selected: studio.category == category) {
                                studio.category = category; studio.onlySaved = false
                            }
                        }
                    }
                }
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack {
                        chip("All collections", selected: studio.batchFilter == nil) { studio.batchFilter = nil }
                        ForEach(PoseBatch.allCases) { batch in
                            chip(batch.title, selected: studio.batchFilter == batch) { studio.batchFilter = batch }
                        }
                    }
                }
                Text("\(poses.count) poses").font(.caption)
                if poses.isEmpty {
                    ContentUnavailableView("No poses found", systemImage: "bookmark")
                }
                LazyVGrid(columns: [.init(.flexible()), .init(.flexible())], spacing: 18) {
                    ForEach(poses) { pose in
                        PoseCard(pose: pose, height: 184) { studio.selectedPose = pose }
                    }
                }
            }.padding(22)
        }
    }

    private func chip(_ title: String, selected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title).font(.subheadline.weight(.medium)).padding(.horizontal, 13).frame(minHeight: 44)
                .foregroundStyle(selected ? Studio.paper : Studio.ink)
                .background(selected ? Studio.ink : Studio.rose.opacity(0.55), in: Capsule())
        }.buttonStyle(.plain)
            .accessibilityAddTraits(selected ? .isSelected : [])
    }
}

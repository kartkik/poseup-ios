import SwiftUI

struct ContentView: View {
    @State private var studio: StudioViewModel
    @State private var photos: PhotoViewModel
    private let makeCameraService: () -> any CameraCapturing

    init(studio: StudioViewModel, photos: PhotoViewModel, makeCameraService: @escaping () -> any CameraCapturing) {
        _studio = State(initialValue: studio)
        _photos = State(initialValue: photos)
        self.makeCameraService = makeCameraService
    }
    @State private var showsAngles = false

    var body: some View {
        @Bindable var studio = studio
        Group {
            if studio.showsFirstShoot {
                FirstShootView(preferred: studio.preferredBatch) { batch, start in
                    studio.finishOnboarding(batch: batch)
                    if start { studio.selectedPose = batch?.representative ?? Pose.originals[0] }
                }
            } else {
                studioTabs
            }
        }
        .preferredColorScheme(studio.showsFirstShoot ? .dark : .light)
        .sheet(item: $studio.selectedPose, onDismiss: studio.poseSheetDidDismiss) { pose in
            PoseDetailView(studio: studio, pose: pose)
        }
        .sheet(isPresented: $showsAngles) {
            AngleView { studio.storeAngle($0) }
        }
        .fullScreenCover(item: $studio.cameraRoute) { route in
            CameraView(pose: route.pose, lens: route.lens, service: makeCameraService()) { photos.addCapture($0) }
        }
    }

    private var studioTabs: some View {
        VStack(spacing: 0) {
            header
            Group {
                switch studio.tab {
                case .discover: ExploreView(studio: studio)
                case .poses: PoseLibraryView(studio: studio)
                case .camera: ShootHomeView(studio: studio) { photos.addCapture($0) }
                case .photos: PhotoStudioView(model: photos)
                case .profile: ProfileView(studio: studio) { showsAngles = true }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .safeAreaInset(edge: .bottom, spacing: 0) { tabBar }
        }
        .foregroundStyle(Studio.ink)
        .background(Studio.paper.ignoresSafeArea())
    }

    private var header: some View {
        HStack {
            Text("poseup.").font(.system(size: 33, weight: .black, design: .serif)).tracking(-2)
                .accessibilityAddTraits(.isHeader)
            Spacer()
            Button(action: studio.openSavedPoses) {
                Image(systemName: "bookmark").font(.system(size: 19)).frame(width: 44, height: 44)
                    .background(Circle().strokeBorder(Studio.rule))
                    .contentShape(Circle())
            }
            .accessibilityLabel("Saved poses")
        }
        .padding(.horizontal, 22).padding(.vertical, 6)
    }

    private var tabBar: some View {
        HStack(spacing: 0) {
            ForEach(StudioViewModel.Tab.allCases, id: \.self) { tab in
                Button {
                    studio.tab = tab
                    if tab == .poses { studio.onlySaved = false }
                } label: {
                    VStack(spacing: 5) {
                        Image(systemName: tab.icon).font(.system(size: 19, weight: .medium))
                            .frame(width: 48, height: 32)
                            .background(studio.tab == tab ? Studio.rose : .clear, in: Capsule())
                        Text(tab.rawValue).font(.caption2.weight(.semibold))
                    }
                    .frame(maxWidth: .infinity, minHeight: 48)
                    .contentShape(Rectangle())
                }
                .accessibilityAddTraits(studio.tab == tab ? .isSelected : [])
                .accessibilityIdentifier("tab.\(tab.rawValue)")
            }
        }
        .buttonStyle(StudioPressStyle())
        .padding(.top, 9).padding(.bottom, 4)
        .background(Studio.paper)
        .overlay(alignment: .top) { Rectangle().fill(Studio.rule).frame(height: 1) }
    }

}

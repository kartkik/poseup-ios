import AVFoundation
import SwiftUI

struct CameraView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.scenePhase) private var scenePhase
    @State private var model: CameraViewModel
    @State private var shots: [StudioPhoto] = []
    @State private var showsReview = false
    @State private var voiceTask: Task<Void, Never>?
    @State private var flipTask: Task<Void, Never>?
    let onCapture: (Data) -> StudioPhoto?

    init(pose: Pose?, lens: CameraLens, service: any CameraCapturing, onCapture: @escaping (Data) -> StudioPhoto?) {
        self.onCapture = onCapture
        _model = State(initialValue: CameraViewModel(lens: lens, pose: pose, service: service))
    }

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            if model.ready {
                GeometryReader { geometry in
                    ZStack {
                        CameraPreview(session: model.service.session, lens: model.lens, mirrored: model.mirrored)
                        if model.showsTargetGuide, let pose = model.target {
                            let size = geometry.size
                            let box = CGRect(x: size.width * 0.16, y: size.height * 0.17,
                                             width: size.width * 0.68, height: size.height * 0.62)
                            if let reference = model.photoReference?.fitted(in: box) {
                                LiveBodyOverlay(bodies: [reference], aligned: false, isTarget: true)
                            } else {
                                PoseGuide(pose: pose)
                                    .foregroundStyle(.yellow)
                                    .frame(width: size.width, height: box.height)
                                    .position(x: box.midX, y: box.midY)
                                    .allowsHitTesting(false)
                            }
                        }
                        if model.guides {
                            LiveBodyOverlay(bodies: model.trackedBodies, aligned: model.liveCue == .aligned)
                        }
                    }
                    .onAppear { model.previewSize = geometry.size }
                    .onChange(of: geometry.size) { model.previewSize = $1 }
                }.ignoresSafeArea().accessibilityHidden(true)
            }
            if model.softLight {
                RoundedRectangle(cornerRadius: 48).strokeBorder(Color(red: 1, green: 0.86, blue: 0.68), lineWidth: 26)
                    .ignoresSafeArea().allowsHitTesting(false)
            }
            if let count = model.countdown {
                Text(String(count)).font(.system(size: 90, weight: .light, design: .rounded)).monospacedDigit()
                    .shadow(radius: 8).accessibilityLabel("\(count) seconds")
            }
            VStack(spacing: 12) {
                HStack {
                    control("Close", "xmark") { dismiss() }.accessibilityIdentifier("camera.close")
                    Spacer()
                    if !shots.isEmpty {
                        control("Review photos", "photo.on.rectangle") { openReview() }
                            .disabled(model.busy || model.switching)
                    }
                    Menu {
                        ForEach([0, 3, 5, 10], id: \.self) { seconds in
                            Button {
                                model.timer = seconds
                            } label: {
                                Label(seconds == 0 ? "Timer off" : "\(seconds) seconds",
                                      systemImage: model.timer == seconds ? "checkmark.circle" : "circle")
                            }
                        }
                        Button(model.series ? "Turn series off" : "Hands-free series (5 photos)") { model.series.toggle() }
                        Button {
                            flipTask = Task { await model.toggleMirror() }
                        } label: {
                            Label("Mirror Picture", systemImage: model.mirrored ? "checkmark.circle.fill" : "arrow.left.and.right")
                        }
                        .accessibilityValue(model.mirrored ? "On" : "Off")
                        .disabled(!model.ready || !model.supportsMirroring || model.switching)
                        Button(model.showsTargetGuide ? "Hide target pose outline" : "Show target pose outline") {
                            model.showsTargetGuide.toggle()
                        }
                        Button(model.guides ? "Hide body tracking overlay" : "Show body tracking overlay") { model.guides.toggle() }
                    } label: {
                        Image(systemName: "timer").frame(width: 45, height: 45).background(.black.opacity(0.6), in: Circle())
                    }.accessibilityLabel("Timer and guides").disabled(model.busy)
                    control(model.coaching ? "Mute coach" : "Unmute coach", model.coaching ? "speaker.wave.2" : "speaker.slash") { model.toggleCoaching() }
                    control(model.listensForCommands ? "Stop voice commands" : "Enable voice commands", model.listensForCommands ? "mic.fill" : "mic") {
                        voiceTask?.cancel()
                        voiceTask = Task { await model.toggleVoiceCommands() }
                    }
                }
                Spacer()
                if model.switching {
                    ProgressView("Opening camera…").tint(.white)
                }
                if let error = model.error, !model.ready {
                    Text(error).padding(15).background(.black.opacity(0.75), in: .rect(cornerRadius: 14))
                    if model.permissionDenied {
                        Button("Open Settings") {
                            guard let url = URL(string: UIApplication.openSettingsURLString) else { return }
                            UIApplication.shared.open(url)
                        }.frame(minHeight: 44)
                    }
                }
                Spacer()
                if model.ready && model.coaching {
                    VStack(alignment: .leading, spacing: 6) {
                        if let pose = model.target {
                            HStack(spacing: 10) {
                                PoseArtwork(pose: pose).frame(width: 42, height: 42)
                                    .clipShape(.rect(cornerRadius: 8))
                                Text(pose.title).font(.subheadline.weight(.semibold))
                            }
                        }
                        Text(model.liveCue.text)
                            .font(.subheadline)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(.black.opacity(0.72), in: .rect(cornerRadius: 14))
                } else if model.series {
                    Text("5-photo series").font(.subheadline).padding(8)
                        .background(.black.opacity(0.7), in: Capsule())
                }
                if let error = model.error, model.ready { Text(error).font(.caption).padding(6).background(.black.opacity(0.8)) }
                HStack {
                    if model.lens == .front {
                        control(model.softLight ? "Turn off soft light" : "Turn on soft light", model.softLight ? "sun.max.fill" : "sun.max") { model.toggleLight() }
                    } else {
                        Text(shots.isEmpty ? "" : "\(shots.count)").font(.headline.monospacedDigit()).frame(width: 45)
                            .accessibilityLabel("\(shots.count) photos captured")
                    }
                    Spacer()
                    Button {
                        if !model.busy { shots.removeAll() }
                        model.take { data in
                            if let photo = onCapture(data) { shots.append(photo) }
                            else { model.error = "The captured photo could not be opened." }
                        }
                    } label: {
                        ZStack {
                            Circle().strokeBorder(.white, lineWidth: 3).frame(width: 72, height: 72)
                            if model.busy { RoundedRectangle(cornerRadius: 5).fill(.white).frame(width: 24, height: 24) }
                            else { Circle().fill(.white).frame(width: 57, height: 57) }
                        }
                    }.contentShape(.circle)
                    .buttonStyle(StudioPressStyle())
                    .accessibilityLabel(model.busy ? "Cancel capture" : "Take photo").disabled(!model.ready || model.switching)
                    Spacer()
                    Button {
                        flipTask = Task { await model.selectLens(model.lens.opposite) }
                    } label: {
                        VStack(spacing: 4) {
                            Image(systemName: "arrow.triangle.2.circlepath.camera").font(.headline)
                            Text(model.lens == .rear ? "Front" : "Rear").font(.caption2.weight(.semibold))
                        }
                        .frame(minWidth: 52, minHeight: 52)
                        .background(.black.opacity(0.65), in: .rect(cornerRadius: 16))
                        .contentShape(.rect(cornerRadius: 16))
                    }
                    .buttonStyle(StudioPressStyle())
                    .accessibilityLabel("Switch to \(model.lens.opposite.title.lowercased())")
                    .accessibilityIdentifier("camera.switch")
                    .disabled(model.busy || model.switching || model.permissionDenied)
                }.padding(.horizontal, 18)
            }.padding(16)
        }
        .foregroundStyle(.white)
        .tint(.white)
        .preferredColorScheme(.dark)
        .task { await model.prepare() }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active && model.permissionDenied && !showsReview {
                flipTask = Task { await model.prepare() }
            }
        }
        .onChange(of: model.busy) { wasBusy, isBusy in
            if wasBusy && !isBusy && model.ready && !shots.isEmpty { openReview() }
        }
        .sheet(isPresented: $showsReview, onDismiss: {
            flipTask = Task { await model.prepare() }
        }) {
            if let latest = shots.last { CaptureReviewView(photos: shots, latestID: latest.id) }
        }
        .onDisappear { voiceTask?.cancel(); flipTask?.cancel(); model.stop() }
    }

    private func openReview() {
        voiceTask?.cancel()
        model.stop()
        showsReview = true
    }

    private func control(_ title: String, _ icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon).frame(width: 45, height: 45).background(.black.opacity(0.6), in: Circle())
                .contentShape(Circle())
        }.buttonStyle(StudioPressStyle()).accessibilityLabel(title)
    }
}

private struct CameraPreview: UIViewRepresentable {
    let session: AVCaptureSession
    let lens: CameraLens
    let mirrored: Bool

    func makeUIView(context: Context) -> Preview {
        let view = Preview()
        view.previewLayer.session = session
        view.previewLayer.videoGravity = .resizeAspectFill
        return view
    }
    func updateUIView(_ view: Preview, context: Context) {
        guard view.configuredLens != lens || view.configuredMirror != mirrored,
              let connection = view.previewLayer.connection else { return }
        view.configuredLens = lens
        view.configuredMirror = mirrored
        if connection.isVideoRotationAngleSupported(90) { connection.videoRotationAngle = 90 }
        if connection.isVideoMirroringSupported {
            connection.automaticallyAdjustsVideoMirroring = false
            connection.isVideoMirrored = mirrored
        }
    }
    final class Preview: UIView {
        var configuredLens: CameraLens?
        var configuredMirror: Bool?
        override class var layerClass: AnyClass { AVCaptureVideoPreviewLayer.self }
        var previewLayer: AVCaptureVideoPreviewLayer { layer as! AVCaptureVideoPreviewLayer }
    }
}


import SwiftUI

struct FirstShootView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var model: OnboardingViewModel
    @State private var editedPreview = false
    let finish: (PoseBatch?, Bool) -> Void

    init(preferred: PoseBatch?, finish: @escaping (PoseBatch?, Bool) -> Void) {
        _model = State(initialValue: OnboardingViewModel(preferred: preferred))
        self.finish = finish
    }

    var body: some View {
        VStack(spacing: 0) {
            navigation
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    VStack(alignment: .leading, spacing: 10) {
                        Text(model.step.title)
                            .font(.system(.largeTitle, design: .serif))
                            .accessibilityAddTraits(.isHeader)
                        Text(model.step.detail)
                            .font(.subheadline)
                            .foregroundStyle(Studio.paper.opacity(0.79))
                    }
                    switch model.step {
                    case .collection:
                        collections
                    case .pose, .guide, .bestShots, .editor, .ready:
                        preview
                    }
                }
                .padding(24)
                .id(model.step)
                .transition(reduceMotion ? .identity : .opacity.combined(with: .offset(y: 12)))
            }
            footer
        }
        .foregroundStyle(Studio.paper)
        .background {
            LinearGradient(colors: [Studio.ink, Color(red: 0.11, green: 0.035, blue: 0.075)], startPoint: .topLeading, endPoint: .bottomTrailing)
                .ignoresSafeArea()
        }
        .tint(Studio.paper)
        .preferredColorScheme(.dark)
        .task(id: model.step) {
            editedPreview = false
            guard model.step == .editor else { return }
            if reduceMotion {
                editedPreview = true
                return
            }
            do { try await Task.sleep(for: .milliseconds(180)) } catch { return }
            withAnimation(.easeInOut(duration: 0.7)) { editedPreview = true }
        }
        .onChange(of: reduceMotion) { _, enabled in
            if enabled && model.step == .editor { editedPreview = true }
        }
    }

    private var navigation: some View {
        VStack(spacing: 10) {
            HStack {
                if model.step != .collection {
                    Button("Back", systemImage: "chevron.left") { advance(model.back) }
                        .labelStyle(.iconOnly)
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                } else {
                    Text("poseup.").font(.system(size: 31, weight: .black, design: .serif)).tracking(-1.5)
                }
                Spacer()
                Button("Skip") { finish(model.batch, false) }
                    .font(.subheadline.weight(.semibold))
                    .frame(minWidth: 44, minHeight: 44)
                    .contentShape(Rectangle())
            }
            ProgressView(value: Double(model.step.rawValue + 1), total: Double(OnboardingViewModel.Step.allCases.count))
                .tint(Studio.rose)
                .accessibilityLabel("Onboarding progress")
                .accessibilityValue("Step \(model.step.rawValue + 1) of \(OnboardingViewModel.Step.allCases.count)")
        }.padding(.horizontal, 24).padding(.top, 8)
    }

    private var collections: some View {
        VStack(spacing: 12) {
            HStack(alignment: .top, spacing: 12) {
                ForEach(PoseBatch.allCases) { batch in
                    Button { advance { model.select(batch) } } label: {
                        VStack(alignment: .leading, spacing: 8) {
                            PoseArtwork(pose: batch.representative).frame(height: 160)
                                .clipShape(.rect(cornerRadius: 13))
                            HStack {
                                Text(batch.title).font(.headline)
                                Spacer(minLength: 0)
                                if model.chosen && model.batch == batch { Image(systemName: "checkmark.circle.fill") }
                            }
                        }.padding(9)
                            .background(.white.opacity(0.09), in: .rect(cornerRadius: 17))
                            .overlay {
                                RoundedRectangle(cornerRadius: 17).strokeBorder(model.chosen && model.batch == batch ? Studio.rose : .clear, lineWidth: 2)
                            }
                            .contentShape(.rect(cornerRadius: 17))
                            .scaleEffect(!reduceMotion && model.chosen && model.batch == batch ? 1.025 : 1)
                    }
                    .buttonStyle(StudioPressStyle())
                    .accessibilityAddTraits(model.chosen && model.batch == batch ? .isSelected : [])
                }
            }

            Button {
                advance { model.select(nil) }
            } label: {
                HStack {
                    Label("Show me both", systemImage: "rectangle.grid.2x2")
                    Spacer()
                    if model.chosen && model.batch == nil { Image(systemName: "checkmark.circle.fill") }
                }.font(.headline)
                    .padding(14).frame(minHeight: 48)
                    .background(.white.opacity(0.09), in: .rect(cornerRadius: 14))
                    .contentShape(.rect(cornerRadius: 14))
            }
            .buttonStyle(StudioPressStyle())
            .accessibilityAddTraits(model.chosen && model.batch == nil ? .isSelected : [])
        }
    }

    private var preview: some View {
        VStack(alignment: .leading, spacing: 12) {
            switch model.step {
            case .pose, .ready:
                PoseArtwork(pose: model.sample, alignment: .top)
                    .frame(height: 280).clipShape(.rect(cornerRadius: 14))
                Text(model.sample.title).font(.headline)
                if model.step == .ready, let first = model.sample.directions.first {
                    Text(first).font(.subheadline)
                }
            case .guide:
                ZStack {
                    PoseArtwork(pose: model.sample, alignment: .top)
                    Color.black.opacity(0.36)
                    PoseGuide(pose: model.sample).foregroundStyle(.white).padding(.vertical, 12)
                    if !reduceMotion { GuideScanLine() }
                }.frame(height: 280).clipShape(.rect(cornerRadius: 14))
                Label("Follow the pose outline", systemImage: "viewfinder").font(.headline)
            case .bestShots:
                HStack(alignment: .top, spacing: 6) {
                    ForEach(Array(Pose.originals.prefix(3).enumerated()), id: \.element.id) { index, pose in
                        PoseArtwork(pose: pose, alignment: .top)
                            .frame(height: index == 0 ? 220 : 190).clipShape(.rect(cornerRadius: 10))
                            .overlay(alignment: .topLeading) {
                                if index == 0 {
                                    Image(systemName: "checkmark.circle.fill").foregroundStyle(Studio.paper, Studio.ink).padding(7)
                                }
                            }
                    }
                }
                Label("Compare and choose", systemImage: "photo.on.rectangle.angled").font(.headline)
            case .editor:
                HStack(spacing: 6) {
                    editorSample(edited: false)
                    editorSample(edited: true)
                }
                Label("Save an edited copy", systemImage: "slider.horizontal.3").font(.headline)
            case .collection:
                EmptyView()
            }
        }
        .padding(12)
        .background(.white.opacity(0.10), in: .rect(cornerRadius: 20))
    }

    private func editorSample(edited: Bool) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            PoseArtwork(pose: Pose.originals[0], alignment: .top)
                .saturation(edited && editedPreview ? 0.15 : 1)
                .frame(height: 210)
                .clipShape(.rect(cornerRadius: 10))
            Text(edited ? "Edited" : "Original").font(.caption.weight(.semibold))
        }
    }

    private var footer: some View {
        Button {
            if model.step == .ready {
                finish(model.batch, true)
            } else {
                advance(model.next)
            }
        } label: {
            Text(model.step.button).font(.headline)
                .frame(maxWidth: .infinity, minHeight: 52)
                .foregroundStyle(model.canAdvance ? Studio.ink : Studio.paper.opacity(0.72))
                .background(Studio.paper.opacity(model.canAdvance ? 1 : 0.18), in: Capsule())
                .contentShape(Capsule())
        }
        .buttonStyle(StudioPressStyle())
        .disabled(!model.canAdvance)
        .padding(.horizontal, 24)
        .padding(.vertical, 12)
    }

    private func advance(_ action: () -> Void) {
        if reduceMotion { action() }
        else { withAnimation(.easeInOut(duration: 0.28), action) }
    }
}


private struct GuideScanLine: View {
    @Environment(\.scenePhase) private var scenePhase
    @State private var started = Date()

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30, paused: scenePhase != .active)) { context in
            GeometryReader { geometry in
                let elapsed = max(0, context.date.timeIntervalSince(started))
                let cycle = elapsed.truncatingRemainder(dividingBy: 2.8) / 2.8
                let travel = (1 - cos(cycle * 2 * .pi)) / 2
                Capsule()
                    .fill(Studio.rose.opacity(0.82))
                    .frame(width: geometry.size.width * 0.70, height: 2)
                    .position(x: geometry.size.width / 2, y: geometry.size.height * (0.16 + travel * 0.68))
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

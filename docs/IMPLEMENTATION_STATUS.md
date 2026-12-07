# PoseUp implementation status

This record tracks the local-first iOS release specified in [AGENTS.md](../AGENTS.md). See the [product and App Store roadmap](../POSEUP_ROADMAP.md) for the wider release plan.

## Repository baseline

- The project has one native SwiftUI application target and the PoseUp scheme. The deployment target is iOS 18 and the current bundle identifier is `com.neuware.poseup`. The initial project had no test target. The current shared PoseUp scheme includes PoseUpUITests. There are no external package dependencies or checked-in entitlements.
- The baseline generic iOS build passed using `xcodebuild -project PoseUp.xcodeproj -scheme PoseUp -destination 'generic/platform=iOS' -derivedDataPath /tmp/poseup-verified CODE_SIGNING_ALLOWED=NO build`.
- The asset catalog contains an app icon and three original pose reference photos. The other five existing poses render drawn guides. Asset rights and quality review are still required for a release catalog.
- Baseline storage uses UserDefaults for favorites and preferred portrait angle. Captured originals are stored as UUID-named files in `Documents/PoseUpCaptures`. Imported photos currently last for the active app session.
- Previous simulator launch is recorded in the roadmap. Physical front/rear capture, speech, screen brightness, interruptions, and long sessions remain unverified.

## Feature inventory

| Feature | Status | Current evidence and gaps |
| --- | --- | --- |
| First-shoot onboarding | Implemented | The full-screen tour lets users choose Women, Men, or both, previews four tools, and opens a free starter pose. Users can skip or replay the tour from You. Camera access is requested only by the existing camera flow. |
| F01 Pose discovery | Partial | 116 local poses with search, filters, tips, favorites, guides and recommendations. Two bundled collections supply 54 poses each. All 116 entries have original, AI-generated photographic references. Device-based guide review remains. |
| F02 Guided camera | Partial | Direct front/rear entry, a labelled in-camera switch, timer, soft light, grid and pose guide. Device verification, interruption recovery, exposure, lens controls and orientation coverage remain. |
| F03 Live coach | Partial | Live Vision body landmarks, on-screen tracking, pose suggestions, and stable directional feedback based on the selected reference. Selfies and groups get framing guidance. Device tuning and automatic capture remain. |
| F04 Hands-free | Partial | Five-frame series, cancel and supported on-device English voice commands. Sequential poses and alignment-triggered capture are pending. |
| F05 Angle finder | Partial | Three labeled portrait angles from picker or camera with local quality comparison. Guided geometry and editable preferences remain. |
| F06 Reference scanner | Missing | User-defined pose extraction and manual guide editing remain. |
| F07 Best Shots and gallery | Partial | Local captures, imports, selection and Vision ranking. A just-captured series can be compared and exported from its contact sheet. Persisted session grouping and technical ranking improvements remain. |
| F08 Editor | Partial | Preset strength, light and color adjustments, crop ratios, straighten, rotate, flip, undo/redo, reset, original preview and full-resolution Photos export are available. Persistent draft recipes and physical export checks remain. |
| F09 Composition | Partial | Grid and basic face-framing cues. Composition lessons and horizon detection remain. |
| F10 Shoot planner | Missing | Local checklists, notes and reminders remain. |
| F11 Personalization and accessibility | Partial | Saved poses, angle choice, optional shoot style and selected accessibility labels. Broader settings, localization and accessibility coverage remain. |
| F12 Purchases | Blocked for production | Product configuration and account authorization are needed for production StoreKit testing. The free path is available without purchases. |
| F13 Packs and sync | Missing | Catalog download and iCloud sync are optional later work. Provisioning is outside this increment. |
| F14 Future experiments | Deferred | The local iPhone release takes priority. |

## Ordered implementation backlog

1. First-shoot foundation and local preferences. Implemented with existing entry points and storage keys preserved.
2. Expand the bundled pose catalog with reviewed original references and guides. Basic metadata and tag search are implemented. Add rights records and asset validation alongside new poses.
3. Harden the camera lifecycle and verify both cameras on physical devices. Confirm the new review, retake, edit, and Photos export flow on physical devices.
4. Add body landmark coaching and confidence-aware hands-free capture. Verify preview coordinate transforms, cue timing and cancellation.
5. Add persisted shoot sessions, contact sheets, technical ranking, batch export, and versioned edit recipes.
6. Complete accessibility, locale infrastructure, privacy, automated coverage, and real-device release gates.
7. Tackle the P1 scanner, planner, Pro unlock, packs and optional sync in independent slices. Evaluate technology experiments after P0.

## Migration plan

- Keep the existing bundle identifier, minimum OS, and UserDefaults keys for favorites and portrait angle. Onboarding adds separate version and style keys.
- Keep existing pose IDs when introducing a versioned catalog. Preserve and resolve saved IDs across catalog upgrades.
- Keep reading UUID-based captures from the current directory when adding sessions. Index legacy photos into a local library before moving any files. Stage the new metadata and relative paths atomically, verify originals, and make migration safe to retry.
- Preserve original image files and create new records for edit recipes and thumbnails. Treat missing originals as recoverable data errors and preserve exported Photos assets.

## First-shoot increment

The onboarding view lives in `PoseUp/Features/Onboarding`. The studio view model owns starter selection and writes versioned preferences. Existing favorites and angle preferences use their prior keys. The first launch stays on Explore with Skip and Try a free pose. Try opens the existing pose detail, then Shoot this pose opens guided capture. Captured photos remain available in the app’s Photos tab.

## Capture review increment

After a single capture or a timed series, PoseUp pauses the camera and opens a capture review. A series opens with the latest photo selected for preview, with thumbnails for comparing frames and toggles for choosing which originals to export. The editor is available from the preview. Back to camera resumes the camera for another shot. Completed captures still use the existing on-disk UUID files. Photos export uses the same permission and save service for the editor and review.

The generic iOS build passed for onboarding and again with capture review. Real-device camera, permission, and export scenarios and automated UI coverage remain release work.


## Catalog and verification

All eight existing pose IDs are preserved. Pose details show difficulty, subject count, camera framing and light, and multiword search also matches category and tags. The catalog still contains eight poses.

- The final generic iOS build passed. A simulator build containing the new onboarding and capture review launched on an iPhone 17 Pro, and its first-run Explore screen was visually checked. The simulator launch verifies presentation only.
- The catalog and onboarding smoke tests passed using the app’s model source and an isolated UserDefaults suite. They cover first run, skipping, replay, starter selection, legacy favorites and angle preferences, unique pose IDs, and multiword tag search.
## Video-inspired onboarding, editor, and pose collections

- The revised tour launches once after upgrade, presents collection preference and previews of Pose, Guide, Best Shots, and the editor, then offers a free starter. It uses PoseUp artwork and wording. Existing favorites and portrait angle remain compatible.
- Women and Men each include nine distinct stances with six arm variations, for 108 new guide geometries and 116 total catalog entries. The original illustrated thumbnails were drawn from the same geometry used in camera and are now the fallback for the photo assets. They work offline as built-in collections and are open to everyone.
- Open an imported or captured photo from Photos or the capture review to edit it. Editing uses an original image and an in-memory recipe, with independent preview and background full-resolution export.
- Generic iOS and simulator builds passed. The revised collection picker was visually verified on launch on an iPhone 17 Pro simulator. Smoke checks cover batch counts and guide uniqueness, collection filtering and persistence, onboarding navigation, and edited image geometry and JPEG export.

Run the smoke checks on macOS with this command sequence.

```sh
xcrun swiftc -default-isolation MainActor \
  PoseUp/Poses.swift PoseUp/App/StudioViewModel.swift \
  PoseUp/Features/PoseCatalog/PoseBatches.swift PoseUp/Features/Camera/CameraLens.swift \
  PoseUp/Features/Onboarding/ShootStyle.swift \
  PoseUp/Features/Onboarding/OnboardingViewModel.swift \
  PoseUp/Features/PhotoEditor/EditRecipe.swift \
  PoseUp/Features/PoseCoach/PoseTracking.swift PoseUp/Features/PoseCoach/LivePoseCoach.swift \
  Tests/CatalogSmoke.swift -o /tmp/poseup-catalog-smoke
/tmp/poseup-catalog-smoke PoseUp/Assets.xcassets
```


## Photographic reference asset provenance

The three existing Wall, Stairs, and Mirror images and the 113 new `Pose-*` assets are original OpenAI ImageGen outputs. The new Women and Men batches use 18 source contact sheets with six separately cropped poses per sheet. The five remaining original poses use a separate source sheet. The bundled JPEGs include no externally sourced photography. The library, pose detail, and onboarding use the same asset names, and manual outlines remain available in the camera. The generated photos are visual references, so joint position and framing can vary from the manual outline.


## Camera entry and MVVM structure

- Shoot offers explicit Front camera and Rear camera cards. Pose details offer a front camera action, and selfie poses open in front by default. The camera labels the switch by its destination. The preview mirrors the front lens, and a failed switch can preserve an already available lens. Device availability and camera permission are handled separately.
- The app composes the studio and photo view models and injects camera and photo services. Views and view models live in their feature folders. Camera session work, photo persistence, image analysis, and photo export are under Services. The camera route preserves lens and pose while dismissing the detail sheet before presenting the camera.
- Onboarding animates card selection, page transitions, a guide scan, and the editor comparison using native SwiftUI. Reduce Motion removes the moving guide and page movement. Main navigation and camera controls have explicit tap regions, and Photos exposes edit and select as separate controls.
- The smoke tests cover camera lens routing from the Shoot tab and pose details. The shared scheme includes simulator interaction tests for onboarding, replay, camera entry, and returning to the tabs. Physical front/rear capture and preview mirroring still require an iPhone.

The generic iOS build and the catalog smoke checks passed. The shared scheme ran three UI tests on the iPhone 17e simulator with zero failures. Coverage includes the guided tour and its Back and Skip actions, opening a pose with the front lens selected, both Shoot camera cards, closing the camera, opening the Photos tab, and filtering the pose library. The simulator verifies routing and controls. Real image capture and front preview mirroring still need a physical iPhone.

## Startup responsiveness

The shared PoseUp Run scheme sets `IDEPreferLogStreaming=YES` for Xcode diagnostics. The app opens onboarding or Explore without enumerating capture files. The Photos tab loads stored captures on demand, decodes thumbnails off the main actor, and shows a loading state. The capture directory and original filenames are unchanged. The device build and all three iPhone 17e simulator UI tests passed. The connected iPhone was running PoseUp at inspection time and returned no PoseUp-named crash reports. That observation does not identify the reason for its reported black screen.

On the connected iPhone 13, Xcode reported that the old PoseUp process already had a debugger. The signed update installed over the existing bundle. The launch command continued to time out until the stale device debug server was terminated. CoreDevice then reported a successful launch and showed the new PoseUp process running. The shared Xcode Run scheme now starts without attaching LLDB and retains `IDEPreferLogStreaming=YES`.


## Live camera pose coaching

Vision analyzes sampled camera frames on a separate serial queue. The camera overlay draws detected joints and omits missing points. The view model compares a confident single-person observation with a selected reference or suggests the closest catalog pose when the user starts in Shoot. When a bundled photo yields complete landmarks, it becomes the reference. The catalog guide provides a fallback. A cue must persist across multiple samples before display, and spoken cues have a cooldown. Selfies get face framing and two-person poses get group framing. Hands-free timed shooting remains user-controlled.

The signed iOS build and deterministic smoke checks passed, including missing landmarks, a measured wrist cue, automatic pose choice, and aspect-fill overlay coordinates. Live front and rear framing and coaching still require interactive device testing.

The camera also shows a dashed target pose outline alongside the solid live body overlay. The target uses the detected reference geometry when available and the catalog guide otherwise. Both overlays can be toggled independently under Timer and guides.

Timer and guides also includes Mirror Picture for supported front and rear cameras. The preview, Vision video output, and captured photo use the same mirror setting. Each lens keeps its own setting while the camera is open. Front starts on and rear starts off.

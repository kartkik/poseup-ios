# PoseUp — Production engineering instructions for Codex

## 1. Mission and scope

Build PoseUp into a polished, privacy-first personal photography assistant for iPhone, with Android planned later. The core loop is discover a pose → receive live guidance → capture hands-free → select best shots → edit → save/share. Native SwiftUI and **MVVM** are mandatory. No custom backend is required for the initial release. This is an implementation specification, not a claim that features already exist.

The supplied product roadmap reports eight poses, favorites, daily tips, portrait angle comparison, guided camera, timers, hands-free capture, local photo ranking and editing, and a successful simulator launch. Camera, microphone and soft light require physical-device testing. Verify all of these against the repository; do not assume the report is current.

## 2. Working rules

- Before editing, inspect repository instructions, git status, targets, schemes, deployment target, entitlements, dependencies, assets, tests and existing feature flows. Read existing README and project files. Never discard uncommitted user edits.
- Run a baseline build/tests where possible; record actual results. On a non-Mac host, report Xcode/device tests as unverified, not passed.
- Preserve existing working features, bundle identity, storage and user data. Refactor incrementally; no wholesale project rewrite, unnecessary dependency, or unrelated redesign.
- Produce a feature inventory with statuses (existing/partial/missing/blocked), an ordered implementation backlog, and a migration plan. Keep docs/IMPLEMENTATION_STATUS.md updated per phase with evidence and remaining work.
- Implement in small vertical slices with working navigation, real behavior, tests and failure states. Do not use static fake scores, fake premium entitlements, mock production data or placeholder buttons. Disable unavailable features with an explanation or omit until ready.
- Reuse existing project conventions where compatible with MVVM. Do not invent SDK APIs. Verify availability against installed SDK and official documentation; gate hardware/OS-dependent APIs.
- No secrets, photo uploads, tracking SDKs, account requirement, or network dependency for core functionality. Do not change signing, publish, charge money or provision external services without authorization.
- Ask only for decisions that materially affect the product or irreversible actions; make reversible implementation choices and document them.

## 3. Architecture: feature-first MVVM

Views render observable state and dispatch user intents. ViewModels own presentation state, validation, navigation intent and task lifetimes; services own camera, ML, persistence and purchases. Models are typed, Codable where appropriate, and independent of SwiftUI. Use protocols at I/O boundaries and inject dependencies via a composition root, not global mutable singletons. Add small use cases only for genuinely shared workflows; avoid unnecessary Clean Architecture ceremony.

```text
PoseUp/
  App/                     # app entry, dependency container, router
  Core/
    DesignSystem/          # tokens, reusable controls, accessibility
    Models/                # shared value types and errors
    Permissions/
    Utilities/
  Features/
    Onboarding/            # View, ViewModel, Models
    Explore/
    PoseDetails/
    SmartCamera/
    PoseCoach/
    AngleFinder/
    ReferenceScanner/
    Sessions/
    BestShots/
    PhotoEditor/
    ShootPlanner/
    Favorites/
    Profile/
    Purchases/
  Services/
    Camera/
    PoseDetection/
    PoseMatching/
    ImageAnalysis/
    VoiceGuidance/
    ImageProcessing/
    Storage/
    Catalog/
    Purchases/
    Notifications/
  Resources/               # licensed assets, catalog, ML models, localization
  Tests/
  UITests/
  docs/
```

- Use SwiftUI with UIKit bridges only when required. Use @Observable (or ObservableObject/@Published if deployment target requires), @MainActor ViewModels, explicit loading/empty/content/error state, stable IDs and typed navigation routes. Views must not perform inference, database queries or camera session configuration directly.
- Use Swift concurrency and structured tasks; cancel on disappearance/deinit as appropriate. Avoid retain cycles. Use a serial capture-session execution context, isolated inference and file I/O, bounded queues, and main-actor state publication. Do not use unchecked Sendable as a shortcut.
- Recommended service interfaces: CameraService (configure/start/stop/preview/capture/settings), PoseDetector (frame → landmarks), PoseMatcher (landmarks + reference → match), CoachingService (result → cue), PhotoRepository (transactional CRUD), PoseRepository (catalog/search/favorites), ImageAnalyzer (quality metrics), ImageEditor (non-destructive render/export), SpeechService (speak/recognize if supported), PurchaseService (verified entitlements).
- Inject deterministic fakes into tests and SwiftUI previews only. Handle cancellations and typed errors. Separate public settings from sensitive content.
- Use AVFoundation, Vision, Core ML when justified, Core Image, ImageIO, PhotoKit/PhotosPicker, AVSpeechSynthesizer, Speech (check on-device availability), SwiftData or existing persistence, FileManager, StoreKit 2, UserNotifications, App Intents. Keep existing minimum OS unless a change is justified and approved.

## 4. UX and design system

Use a premium camera-first design: dark charcoal and subtle lime accent, generous whitespace, edge-to-edge photography, accessible contrast, consistent typography, adaptive light mode, clear status and restrained motion. Preserve the current app identity where possible. Generate original or licensed reference assets; never ship scraped images without rights.

Five tabs: Explore, Coach, Shoot (prominent central camera action), Studio, Profile. Support deep links to pose/session, sensible back behavior, restored navigation where appropriate, and no permission requests at launch without context.

| Screen | Required UI/behavior |
|---|---|
| First launch | Brief value explanation, optional style selection, skip, free starter pose, no forced sign-in |
| Explore | Search, categories, featured packs, recent/favorites, grid, filters, offline and empty states |
| Pose detail | Reference, outline, three cues, difficulty, lens/distance/lighting/framing, variations, favorite, shoot |
| Coach | Learn, angle finder, reference import, composition lessons, solo/group modes |
| Shoot | Preview, overlay, feedback, shutter, lens, camera switch, timer, flash, exposure, gallery, accessibility |
| Session review | Contact sheet, selected shots, analysis progress, compare, retake, edit, export |
| Studio | Local sessions/photos, sort/filter, search, favorites, batch actions, storage use |
| Editor | Preview, adjustment sliders, presets, crop, undo/redo, before/after, export |
| Planner | Collections, shot list, inspiration, outfit/location notes, reminders, shoot sequence |
| Profile | Saved poses, settings, privacy, accessibility, Pro, restore, help, data deletion |
| Paywall | Clear real price, terms, benefits, restore, dismissal, pending/error states |

All controls need functional actions, VoiceOver labels and logical order, Dynamic Type, large hit targets, Reduce Motion support and accessible non-color-only guidance. Test small and large screens, portrait/landscape where supported, permission denial and empty/loading/error/retry states.

## 5. Feature backlog and acceptance criteria

Priority: P0 launch; P1 post-launch; P2 feasibility/expansion. All features below belong to the roadmap; P2 must not delay reliable P0.

### F01 — Pose library and discovery (P0)
- Preserve existing poses; grow toward 100–150 quality-reviewed original poses; prioritize quality over count. Expand toward 500+ via packs. Categories: solo, casual, portrait, men/women optional style filters, couples, group, travel, street, mirror selfie, sitting, professional, night, fitness, traditional, fashion, beach, car/bike, graduation, family, birthday, candid, festival, maternity.
- Each pose includes thumbnail, reference photo, transparent guide, normalized landmarks where applicable, short actionable instructions, difficulty, lens suggestion, camera height/angle, distance, lighting direction, framing, environment, orientation, subject count, tags, variations, attribution/rights metadata.
- Search across labels/tags, filter, favorites, custom collections, recent history, daily tips, recommendations based on preferences/saved poses (not appearance). Bundle usable free catalog.
- Acceptance: catalog loads in airplane mode, invalid assets handled gracefully, favorites persist after restart, every released reference has confirmed rights and usable guide, no dead ends.

### F02 — Guided camera (P0)
- Use an in-app AVCaptureSession. Front/rear switching, supported lens/zoom selection, flash/torch and optional front-screen soft light, tap focus/exposure, grid, level, adjustable mirrored overlay opacity, timer (3/5/10 seconds plus optional custom), burst/interval capture, preview and retake.
- Configure device capabilities dynamically; disable unsupported options. Preserve capture orientation, aspect-fill transforms and front-camera mirror behavior. Keep output clean (overlay not baked in unless requested). Save only after a successful capture; support HEIF/JPEG where appropriate.
- Handle permission denied/restricted, interruption, runtime error, background/foreground, thermal pressure, disk full, rapid shutter, scene transitions. Restore screen brightness after soft light. Stop session on exit. No inference on the main thread.
- Acceptance: physical front/rear tests, output matches orientation, interruption recovery, manual mode works without ML, no lost photos or duplicate captures, visible countdown and cancellation.

### F03 — Real-time pose coach (P0 single person; P1 multi-person)
- Vision body landmarks with confidence thresholds, face orientation where supported, framing, distance approximation, head/feet cropping, lighting/exposure, horizon, shoulder/hand/leg/head positioning. Provide actionable one-at-a-time cues, overlay, promise-free pose alignment indicator, optional speech and haptics.
- Manual overlay fallback for occlusion, low light, unsupported devices or uncertain tracking. Distinguish image-space left/right from subject-relative guidance. Never imply precise physical distance from monocular image alone.
- Match algorithm: transform reference and observations into a common coordinate system; center on pelvis/torso, scale by reliable torso or shoulder distance, account for mirroring explicitly; compare selected joint angles, body vectors and normalized landmark distances. Preserve intended camera angle rather than rotating it away. Require adequate visible joints.
- Suggested starting score: 100 × weighted mean of bounded joint/angle similarity, weighted by reliability and pose-specific importance; report confidence separately. Tune thresholds on actual data. Do not treat missing points as perfect matches. Use smoothing, hysteresis and cue cooldown; avoid jumpy feedback.
- Auto capture state machine: idle → tracking → aligned → stable hold → countdown → capture → cooldown → tracking/review. Recheck tracking and alignment at shutter, cancel when user leaves frame or presses stop. Provide configurable thresholds; e.g. start testing at 85% match sustained for 0.8–1.5 seconds, not guaranteed production values.
- Acceptance: deterministic coordinate-transform tests, varying body proportions and clothing, front/rear mirror, occlusions, wheelchair/seated and adaptive poses; no fabricated score on low confidence; no unwanted capture after cancellation. Match evaluates pose, never attractiveness.

### F04 — Hands-free and solo travel (P0)
- Tripod mode, countdown, repeat interval, auto capture when aligned, optional offline voice prompts, supported on-device voice commands, pause/stop, shot count, sequential pose collection. User chooses when hands-free mode is armed.
- If speech recognition cannot run locally, use timer/manual/haptic fallback; never silently send audio to cloud. Handle audio interruption and permission separate from camera.
- P1: gesture trigger, smile trigger (opt-in, robust fallback), movement/candid mode, Bluetooth shutter support only where documented, Apple Watch remote prototype.
- Acceptance: complete multi-pose shoot without touching phone between captures; cancellation immediately stops pending work; session retains earlier shots when interrupted.

### F05 — Angle finder (P1; preserve current implementation)
- Guided repeatable photos: front, left/right three-quarter, profiles, optional high/eye/low camera angles. Compare technical sharpness, exposure, framing, and user favorite/style selection. Save photography preferences and offer recommendations.
- Acceptance: all angles labeled, editable user preference, transparent quality indicators. No facial identity inference, beauty rating, or body-shape judgment.

### F06 — Custom reference scanner (P1)
- Import selected user image through PhotosPicker, detect pose, display editable normalized guide, add cues and title/category, save locally. Support crop/rotate/mirror, duplicate detection, confidence warning, manual fallback. Keep imported content private; do not republish screenshots or claim rights.
- Acceptance: import works offline on supported devices; handles no person/multiple people/low confidence; saved custom pose is selectable in camera and deletable.

### F07 — Best Shots and gallery (P0)
- Session grouping, thumbnails, full-resolution originals, comparison, duplicate/near-duplicate grouping, local quality ranking by blur/sharpness, exposure, framing, intended alignment and optional eye closure/expression detection where supported. Rank within session, explain factors, allow manual override.
- Do not judge attractiveness or identity. Missing criteria are unavailable, not zero. Use bounded background processing and cancellable tasks. Never auto-delete based on score.
- Acceptance: compare/select/export multiple photos, no reference loss, ranking reproducible for same inputs, disk failure and cancellation handled, deletion confirmation and clear photo-library semantics.

### F08 — Photo editor (P0 basics, P1 advanced)
- Non-destructive recipes: exposure, contrast, brightness, saturation, highlights/shadows, temperature/tint, straighten, crop, rotate, flip, preset intensity, auto enhancement, before/after, undo/redo/reset. Presets: cinematic, warm/golden, monochrome, natural, film.
- Crop ratios include original, 1:1, 4:5, 9:16, 16:9, 3:4. Export full-res or selected size/format, copy not overwrite; share sheet, save to Photos, optionally remove location metadata. Keep color/orientation metadata correctly.
- P1: supported foreground segmentation/background removal or portrait blur, collage, watermark-free export, social crops. P2: object removal feasibility, RAW capture/edit support, video and reel editing.
- Acceptance: originals unchanged, undo restores recipe, export reflects preview, no memory spikes on large images, cancellation and low storage handled.

### F09 — Composition assistant (P0 basic; P1 advanced)
- Rule of thirds, symmetry, center/negative-space/leading-line lessons and guides, horizon, cropped-subject warnings, exposure feedback. P1 clutter and lighting direction suggestions with uncertainty fallback.
- Acceptance: guides align with preview, manual toggle, cues avoid conflict and are accessible. No invented scene understanding.

### F10 — Shoot planner (P1)
- User-created plans with title, ordered pose/checklist, photo references/mood board, outfit/location notes, optional local reminders, completion status, history, duplicate plan, automatic next pose. Offline first.
- Acceptance: plans persist, reminders opt-in/cancel/reschedule, shoot sequence survives restart, no location permission unless a specific opt-in feature needs it.

### F11 — Personalization/accessibility/utility (P0/P1)
- Favorites, recent history, style preferences, daily tips, tutorial reset, clear cache vs delete data, camera defaults, overlay opacity, feedback toggles, speech language, haptics, accessibility, localization infrastructure.
- P1: App Intents/Shortcuts for favorite pose or timed shoot, widgets, optional challenges and local reminders. Never force engagement notifications.
- Acceptance: settings persist; delete-all clearly describes local and exported photos, requires confirmation, removes owned data but never unrelated Photos assets.

### F12 — Monetization (P1; launch with free core)
- StoreKit 2 non-consumable lifetime Pro and optional one-time themed packs. Free tier must complete a full guided shoot and watermark-free basic export. Premium may include advanced coaching, reference scanner, extended packs, editor presets, travel sequencing, advanced analysis.
- Use configured product IDs, verified transactions, current entitlements, transaction updates, restore, pending/revoked/refunded state, localized prices and error handling. Never hardcode entitlement or fake price. Test StoreKit configuration and sandbox; production requires App Store Connect setup.
- Subscription only if recurring value is validated; credits only for real cloud cost. Suggested pricing experiments (not hardcoded): INR 999–1499 lifetime, INR 99 pack; validate market. Avoid gating existing users out of their own photos.
- Acceptance: purchasing/restore/cancel/pending/revoke/offline entitlement scenarios tested. App launches and free features work when StoreKit unavailable.

### F13 — Content delivery and sync (P1 optional)
- Versioned catalog schema; bundled starter pack; optional public static CDN for free downloadable packs, checksum/size validation, staged atomic install, quota/LRU policy and offline cache. Paid content must have deliberate access control, not secret URLs embedded in app.
- Optional CloudKit private sync for favorites/settings/plans after user consent; captures remain local by default. Handle conflicts, unavailable accounts and offline changes.
- Acceptance: malformed or failed downloads never replace valid catalog; cancellation and rollback; no silent upload of personal photos.

### F14 — Future experiments (P2)
- Environment-aware suggestions, generated original pose concepts, AR placement, multi-person/couple synchronization, photographer mode for friend behind camera, golden-hour assistant, Watch remote, video pose coach, challenges, creator packs, interactive lessons, wallpaper maker, RAW/reels.
- Prototype and measure each capability before declaring supported. No promise of coaching over standalone Apple Camera; in-app camera is the supported core. Never use unsupported overlay/preview access tricks.
- Community, creator uploads, shared shoots, cross-platform accounts, cloud coach/best shots only after validation and separate backend approval. Require moderation/report/block, ownership/rights, consent, deletion, cost limits, identity and private storage.

## 6. Data model and persistence

Use stable UUIDs or versioned string catalog IDs, dates as UTC, explicit enums, schema migrations and small Codable value types. Keep image bytes in app-managed files rather than large database blobs.

| Model | Key fields |
|---|---|
| Pose | id, schemaVersion, title, tags, category, difficulty, subjectCount, referencePath, guidePath, cues, cameraHints, landmarkTemplate, variations, license, packID |
| Landmark | jointName, normalizedX/Y, optional depth, confidence, coordinateSpace, subjectID |
| PoseMatch | referenceID, alignment, confidence, visibleJoints, issues, cue, timestamp |
| PosePack | id, version, entitlementID, manifestHash, size, assets, rights |
| Favorite | poseID, createdAt |
| Collection | id, title, orderedPoseIDs, createdAt, updatedAt |
| ShootSession | id, mode, selectedPoseIDs, start/end, status, captureSettings, photoIDs |
| CapturedPhoto | id, sessionID, localOriginalPath, thumbnailPath, createdAt, orientation, dimensions, format, optional qualityMetrics, favorite |
| QualityMetrics | sharpness, exposure, framing, alignment, confidence, algorithmVersion, explanation |
| EditRecipe | photoID, schemaVersion, crop, rotation, adjustments, presetIntensity, operationHistory |
| ShootPlan | id, title, orderedShots, notes, referenceIDs, reminderDate, status |
| UserPreferences | cameraDefaults, feedback, styles, privacySettings, onboardingVersion |
| Entitlement | productID, verifiedState, timestamp (StoreKit is authority) |

- Store originals in protected app-owned Application Support or equivalent persistent directory; caches/thumbnails regenerable in Caches. Exclude sensitive captures from unintended cloud backup where consistent with published privacy behavior. Protect file reads and logs.
- Write temporary files then atomically commit and update DB; clean orphan files safely; reconcile missing files; migrations preserve old metadata and favorites. Do not store absolute device sandbox paths that break after upgrades; use relative identifiers.
- Separate export to Photos from app ownership. Export permissions are requested just in time. Never delete external Photos assets automatically.

## 7. Performance and reliability

- Target smooth preview and responsive UI; begin testing at 5–15 inference frames/sec independently of preview frame rate, bounded one-latest-frame queue, adaptive throttling under thermal pressure. Do not retain pixel buffers unnecessarily. Tune against iPhone 13-class hardware and lower supported devices.
- Target initial coaching feedback under ~250 ms on reference device when feasible; measure P50/P95 rather than promise. Keep shutter responsive; process thumbnails/downsampled images for analysis, not full-resolution buffers in lists.
- Test 30-minute shoot, repeated camera switches, 100+ images, background/foreground, concurrent exports, cancellation, memory warnings and storage exhaustion. Use Instruments, signposts and privacy-safe logs. No raw images, audio, landmarks or personal paths in analytics/logs.
- Define release performance baselines with real-device measurements; set regression thresholds in docs after measuring. Degrade gracefully rather than crash.

## 8. Privacy, security and release operations

- Offline core with no account, no network required; airplane-mode smoke test. Explicit opt-in for any future cloud transfer; no silent speech offload. Do not perform identity recognition, sensitive trait inference or beauty scoring.
- Request camera, microphone, speech and Photos permissions only when relevant; clear purpose strings, denied-state Settings link, limited Photos handling, visible microphone/capture indicators and cancellation.
- Audit privacy manifest, required-reason APIs, dependency licenses, App Privacy disclosures and current App Review requirements before submission. No hardcoded secrets, arbitrary URL execution, insecure download or PII logging.
- Maintain original/licensed pose asset ledger; review inclusivity and adaptive posing. Add privacy policy, support contact, terms where relevant, delete data control and support FAQ.
- If cloud is separately approved: use a small Go/Gin or managed API, PostgreSQL, private object storage, authenticated scoped requests, TLS, rate limits, idempotency for credits, signed expiring uploads, moderation, retention/deletion, audit logs, budgets, monitoring and retries. Never embed server/model provider keys in app. Core remains usable offline.
- Release checklist: real screenshots, icon, launch screen, accessibility, localized listing, current age rating/privacy declarations, support/privacy URLs, review notes, purchase setup, TestFlight internal/external beta, staged release and rollback/incident plan.
- Marketing: PoseUp: Photo Pose Coach (availability unverified), tagline “Never wonder how to pose again.” Target solo travelers, couples and creators. Demonstrate a complete real shoot. Measure aggregate discovery, first successful export, repeat shoots and paid conversion using App Store reporting and optional privacy-preserving telemetry only with appropriate consent.

## 9. Testing and acceptance gates

- Unit tests: landmark normalization including mirror/crop/orientation, angle similarity and missing confidence, cue stability, countdown state machine with fake clock, ranking, edit recipe, catalog parsing/manifest validation, migration, photo file transactions, entitlements, reminders.
- Integration: mock-camera frames through detection/matching/review; storage fault/cancellation; actual bundled catalog assets; StoreKit local tests; import/export roundtrip; offline core.
- UI tests: first run → find pose → permission path → guided capture using test injection → review → edit → export; favorites persistence; delete confirmation; accessibility; restore purchases; empty/error cases. Use test-only injection, never enable fake camera/purchases in release.
- Physical-device matrix: iPhone 13-class and another supported low/high-tier device; both cameras, lens support, varied lighting, skin tones/body proportions/clothing, seated/mobility differences, occlusion, background calls/interruption, speech/soft light, low storage, thermal and 30-minute sessions.
- Discover actual Xcode scheme and simulator using xcodebuild -list and xcrun simctl list devices available. Run xcodebuild build/test with actual scheme and destination, not guessed IDs. Add CI on macOS; lint if existing tooling supports it. No claims of passed real-device tests without evidence.
- Definition of done: feature works end-to-end, no placeholder actions, unit/UI coverage appropriate, graceful fallbacks, accessibility, privacy review, documentation, clean build, no regression and device-specific verification status recorded.

## 10. Implementation sequence

1. Audit and baseline: inventory and status, preserve project, inspect deployment/schemes, document build and known issues.
2. MVVM foundation and design system: dependency injection, navigation, typed errors, reusable views, migrations, first-shoot onboarding.
3. Catalog and discovery: existing eight + curated starter packs, references/rights, search, details/favorites.
4. Camera reliability: real-device capture, settings, overlay, timers, soft light, interruption/error recovery. Do not build complex ML atop unstable camera.
5. Real-time coach and hands-free: detector/matcher, coordinate transforms, confidence, cues, state machine, sequential solo mode, manual fallback.
6. Review and editor: sessions, reliable local persistence, technical ranking, compare, non-destructive editing, export, storage management.
7. Production hardening: tests, accessibility, permissions, offline, performance, privacy, TestFlight and App Store assets. P0 release only after gates.
8. P1: angle finder refinements, custom scanner, planner, premium tools, purchases, optional content packs and sync; each feature tested separately.
9. P2 feasibility: AR, multi-person advanced, watch/video/RAW, creator/cloud features and Android. Require evidence and explicit scope approval before backend.

Keep an approximate 16-week initial planning target only; adjust after repository audit and asset/device testing. Avoid promising dates without evidence.

## 11. Android portability

iOS first, then native Kotlin/Jetpack Compose MVVM, CameraX, MediaPipe Pose Landmarker, LiteRT where needed, Room, GPU/image APIs, TextToSpeech, Google Play Billing. Share versioned JSON catalog schema, semantic landmark mapping, test fixtures, scoring algorithm specification and licensed assets; do not assume iOS and Android joint names, coordinates, OS permissions or entitlements are identical. Android is a separate project/phase, not a reason to destabilize native iOS.

## 12. Start instruction to Codex

Read this document and repository instructions, audit the existing project, create/update docs/IMPLEMENTATION_STATUS.md, then begin the earliest incomplete P0 slice. Continue through phases within the user's authorized scope. For each implementation increment report:
- What was changed and why, including files.
- Working user flow and acceptance criteria met.
- Build/test commands and actual results.
- Any device-only verification, missing assets, SDK limitation or external setup outstanding.
- Next prioritized slice and status update.

Do not stop after merely creating a plan if you can implement the authorized next slice. Do not claim PoseUp is production ready until all P0 release gates are verified.

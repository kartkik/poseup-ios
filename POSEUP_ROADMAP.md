# PoseUp product and App Store roadmap

**Launch recommendation.** Ship PoseUp as a local-first iPhone app without a custom backend. Make one workflow easy to finish on the first launch — choose a pose, take a guided photo, and save it. Use Apple’s managed services for purchases and distribution. Add a backend when a validated feature requires shared data, protected credentials, or paid cloud processing.

PoseUp currently has eight poses, saved favorites, daily tips, portrait angle comparison, a guided camera with timers and hands-free capture, and local photo ranking and editing. The iPhone simulator launch is verified. Camera, microphone, and soft light still need physical-device coverage.

## Features to add

### On-device features with no custom backend

| Priority | Feature | What to build |
| --- | --- | --- |
| Launch | More high-quality poses | Grow the original catalog around solo travel, couples, portraits, and mirror selfies. Start with a well-tested collection for each use case. Give each pose a reference image, three short cues, and an accurate guide. Bundle the starter catalog so it works offline. |
| Launch | Guided first shoot | Open Explore immediately and make one free starter pose easy to try. Ask for camera permission when someone taps Shoot. Show the latest capture with clear options to retake, edit, or save. |
| Launch | Better coaching | Use Vision body landmarks for simple framing feedback, such as cropped feet or a subject outside the guide. Tune the cues with front and rear cameras in varied lighting and keep a manual overlay available when tracking is weak. |
| Launch | Photo workflow | Show a session contact sheet after a timed series, make it easy to compare adjacent shots, and let users export their picks. Add clear recovery for denied permissions and failed captures. |
| Next | Stronger angle recommendations | Compare repeatable portrait angles in a guided capture flow. Recommend poses using the user’s chosen style and their saved poses alongside capture quality. Describe the result as a comparison of the submitted photos. |
| Next | More editing control | Add adjustable preset intensity, more crop ratios, straightening, and undo. Keep edits non-destructive and export a copy. |
| Next | Faster access | Add a Shortcuts action for starting a timed shoot or opening a favorite pose. Add VoiceOver labels, Dynamic Type layouts, visible countdowns, and haptics where they help. |
| Next | Useful reminders and sharing | Offer optional on-device reminders for a saved shoot plan and share user-selected photos through the iOS share sheet. Keep reminders off until the user opts in. |

### Managed services without a custom backend

| Feature | Service | When to add it |
| --- | --- | --- |
| Publish new pose packs between app releases | Host a versioned catalog manifest and image files on static hosting or a CDN. Cache downloads and fall back to bundled packs offline. | When new packs become frequent enough to justify a publishing workflow. Public pack files are suitable for free content. Paid files that require protected delivery need an access-control design. |
| Sync favorites and preferences | CloudKit private database | When users ask for continuity across iPhones or after reinstalling. Start with pose IDs and settings. Keep captures local by default and handle unavailable iCloud accounts. |
| Sell a permanent Pro upgrade or paid pose pack | StoreKit 2 and App Store Connect | When there’s a clear premium benefit. Verify transactions and use StoreKit entitlements for access and restoration. Configure and test products in App Store Connect before offering them in production. |
| Beta feedback and App Store measurement | TestFlight and App Store Connect Analytics | Before launch for beta feedback and after launch for acquisition, conversion, and usage trends available in Apple’s reports. |

[Apple CloudKit documentation](https://developer.apple.com/documentation/cloudkit) · [Apple StoreKit documentation](https://developer.apple.com/storekit/) · [App Store Connect](https://developer.apple.com/app-store-connect/)

### Features that justify a backend

| Feature | What the server handles | Build when |
| --- | --- | --- |
| Optional AI coach | Call the model provider with private credentials, enforce request limits, and monitor latency and cost. Keep the local overlay and basic coaching usable offline. | A prototype consistently gives more actionable directions than the local coach. |
| Cloud Best Shots | Accept just the selected images, run ranking jobs, return structured results, and enforce the published retention and deletion policy. | A blind test with real shoots shows users prefer the cloud rankings enough to justify upload time and cost. |
| Paid AI credits or shared entitlements | Validate StoreKit purchase events, maintain a credit ledger, and make purchase grants and job retries safe against duplicate charges. | Users pay for a feature with a real per-use cost, or access must stay consistent across accounts and platforms. |
| Creator submissions or public pose collections | Store uploads, track rights and approval, moderate content, and support reporting and blocking if users can publish or interact. | Creators can supply a dependable flow of original content and there is capacity to handle moderation. |
| Cross-platform accounts or shared shoots | Manage identity, permissions, sync, and account deletion. | Shared projects or non-Apple devices become a confirmed product requirement. |

For a first backend, use a managed API or serverless function with a database and private object storage only where needed. Price a cloud feature against inference, storage, retry, and support costs. Disclose what is uploaded, where it goes, and when it is deleted. Obtain explicit permission before sharing personal data with third-party AI. Never put provider credentials in the iOS app. [Apple App Review Guidelines](https://developer.apple.com/app-store/review/guidelines/)

**Standalone Apple Camera coaching is a separate feasibility project.** PoseUp currently opens a system camera capture interface. Live coaching while the user is in the standalone Camera app requires a separate prototype for capture permissions, OS behavior, and App Review. A backend by itself cannot provide access to the Camera app’s preview. Prioritize the in-app camera first.

### Monetization to test

- Launch with enough free poses, guided capture, and export for someone to complete a real shoot.
- If users want more, test a one-time Pro unlock for advanced tools or themed packs. A permanent upgrade fits features delivered once and usable offline.
- Consider a subscription once PoseUp can deliver ongoing value, such as consistently updated premium packs or an optional cloud service. Add metered credits only if usage costs make a predictable allowance necessary. Digital unlocks can use Apple In-App Purchase. [Apple App Review Guidelines](https://developer.apple.com/app-store/review/guidelines/) · [Apple subscriptions](https://developer.apple.com/app-store/subscriptions/)

## How users can find PoseUp

| Channel | What to do for PoseUp |
| --- | --- |
| Organic App Store Search | Start with people looking for guided poses, especially solo travelers and friends photographing each other. Use the app name, subtitle, and keyword field to describe the product in language these users type. Localize screenshots and keywords when a storefront shows enough demand. [Apple product page guidance](https://developer.apple.com/app-store/product-page/) |
| App Store Browse and editorial | Submit a featuring nomination for a polished launch or meaningful update. Show the guided-shoot workflow, accessibility, and why it helps someone who usually struggles in photos. Editorial placement is discretionary. [Apple App Store Connect](https://developer.apple.com/app-store-connect/) |
| In-App Events | Once the app can support a real time-limited event, try a weekend portrait challenge that opens directly into the relevant shoot experience. Event cards can surface in Search, Browse, and on the product page. [Apple In-App Events](https://developer.apple.com/app-store/in-app-events/) |
| Creators and referrals | Give travel, portrait, and couple-photography creators a simple demo to film, such as using the wall lean with and without a framing guide. Give each creator their own App Store campaign link. Try a custom product page for solo travel and a second one for couples once the app has enough content for both. [Apple App Analytics](https://developer.apple.com/app-store-connect/analytics/) · [Apple custom product pages](https://developer.apple.com/app-store/custom-product-pages/) |
| Paid App Store Search | After users consistently finish a first shoot and the store page converts, run a capped Apple Ads Search Results test in one storefront. Start with high-intent phrases such as “photo pose guide” and “selfie poses.” Compare acquisition cost and downstream usage by campaign before increasing spend. [Apple Ads placements](https://ads.apple.com/app-store/help/ad-placements/0081-ad-placement-options) |
| Ratings and reviews | Use Apple’s review prompt after a meaningful success, such as saving photos from a completed shoot. Respond to recurring issues in App Store Connect and fix the underlying problem. Avoid incentives or filtering reviewers by sentiment. [Apple product page guidance](https://developer.apple.com/app-store/product-page/) · [Apple App Review Guidelines](https://developer.apple.com/app-store/review/guidelines/) |

### First App Store listing draft

| Field | Draft |
| --- | --- |
| Name | PoseUp: Photo Pose Coach |
| Subtitle | Guided selfies & portraits |
| Category | Photo & Video |
| Keyword field | `posing,angles,camera,timer,tripod,mirror,couple,travel,framing,pictures,editor` |
| First description sentence | Pick a pose, follow a framing guide, and take photos you’re happy to save. |
| First three screenshots | **Find a pose for your shoot** on Explore, **Follow a live framing guide** in Shoot, and **Take a hands-free photo series** with the countdown visible. |
| Follow-up screenshots | Show Best Shots, editing, and angle comparison with real in-app screens and original photos. |

The name is a draft pending availability in App Store Connect. The suggested keywords are hypotheses, so revise them using search and conversion data. Apple’s keyword field has a 100-character limit. For the first Product Page Optimization test, compare a pose-first screenshot sequence with a camera-first sequence and give the test time to gather enough traffic. [Apple product page guidance](https://developer.apple.com/app-store/product-page/) · [Apple Product Page Optimization](https://developer.apple.com/app-store/product-page-optimization/)

### What the App Store can tell you about users

App Store Connect provides aggregate impressions, product page views, conversion, downloads, acquisition sources, storefronts, and eligible engagement or retention metrics. It does not supply a marketing list of installers’ names or email addresses. If users want news from PoseUp, offer a separate, voluntary signup and explain how the address will be used. [Apple App Analytics](https://developer.apple.com/app-store-connect/analytics/) · [Apple App Review Guidelines](https://developer.apple.com/app-store/review/guidelines/)

Track acquisition and product value separately:

- **Discovery:** First-time downloads and conversion by App Store Search, Browse, and attributed campaign links.
- **Activation:** Percentage of new users who save or export a guided photo on their first day. Use TestFlight feedback at first. If you add opt-in product analytics, instrument only the steps needed to answer this question and keep photos and face data out of events.
- **Repeat use:** Day 7 retention and repeat guided shoots. Watch for a pattern across cohorts before expanding advertising.
- **Paid efficiency:** Spend divided by attributed first-time downloads. Where activation can be measured by campaign with appropriate consent, also compare cost per activated user.

These metrics help decide which channel deserves more effort. Install volume depends on the listing, product experience, market, and budget.

## Suggested release order

1. **Before launch.** Test cameras, soft light, speech, timer, export, interrupted sessions, and denied permissions on physical iPhones. Expand the starter poses, refine the first-shoot flow, and invite a small TestFlight group drawn from the intended audience.
2. **At submission.** Prepare screenshots, support and privacy policy links, App Privacy answers, the age rating questionnaire, and review notes that explain the camera and permissions. Show only features available in the submitted build. [Apple App Store Connect](https://developer.apple.com/app-store-connect/) · [Apple App Review Guidelines](https://developer.apple.com/app-store/review/guidelines/)
3. **After launch.** Review first-time downloads, conversion, feedback, and repeat use weekly. Run one listing experiment and one creator campaign before testing paid search.
4. **After repeat use is evident.** Decide between downloadable pose packs, an optional iCloud sync, or one paid upgrade based on customer feedback. Prototype cloud coaching only if local quality is a confirmed limitation.

## AI features for PoseUp

PoseUp already gives basic face-framing cues, compares portrait angles, and uses Vision signals to rank photos. The first upgrade should be a body-aware camera that helps people improve a live shot and can take it when they are ready. Keep the capture loop on the iPhone so it works without an account or connection.

| Priority | Feature | What the user sees | How to build it |
| --- | --- | --- | --- |
| 1 | Live pose coach | A single actionable cue such as “Your feet are out of frame” or “Bring your elbow a little higher,” with an overlay and optional voice guidance. | Run Vision body pose detection on sampled preview frames. Align camera and guide coordinates, compare reliable normalized joints, smooth the result, and limit repeated cues. Fall back to the manual guide when detection confidence drops. |
| 1 | Smart shutter | A hands-free countdown starts after the subject holds the selected pose steadily. A visible stop control cancels the countdown or series. | Feed the same local landmarks into a shutter state machine. Require an explicit arm action and stable tracking, recheck just before capture, and keep the normal timer available. |
| 2 | Best Shots with reasons | Near-duplicates appear together. Recommendations explain technical differences such as sharper detail, less clipped highlights, or a better match to the selected pose. | Build on the current ranking with local image similarity, exposure and sharpness signals, and pose match when available. Show the reason and let the user pick any frame. |
| 2 | Reference-to-pose | Import a pose reference and save an editable guide as a private pose. | Extract body joints with Vision, show what was detected, and let the user adjust the guide. Ask the user which subject to use when more than one is visible and offer a manual path for occlusion. |
| 3 | Smart editing | Preview a crop that keeps feet or faces in frame, straighten a tilted horizon, or blur the background while retaining the subject. | Use subject and horizon detection, saliency, or a foreground mask. Apply suggestions as editable recipes and preserve the original on export. |
| 3 | Text-to-shoot plan | A request such as “three poses for a solo sunset trip” returns actual catalog poses in a suggested sequence. | Start with tags and saved preferences. Optionally use Apple’s Foundation Models framework to interpret free text on supported Apple Intelligence devices. Validate generated IDs against the catalog and use the same search and filters on other devices. |
| Later | Generative edits or scene advice | Remove a selected distraction, replace a background, or ask for feedback on a deliberately selected setup photo. | Trial a server model only if it produces better results than the local options. Keep model credentials on the server, put a cost limit on each job, and set explicit upload, retention, and deletion rules. |

[Apple Vision body pose detection](https://developer.apple.com/documentation/vision/detecting-human-body-poses-in-images) · [Apple Vision capabilities](https://developer.apple.com/documentation/vision) · [Apple Foundation Models availability](https://developer.apple.com/documentation/FoundationModels/) · [Apple App Review Guidelines](https://developer.apple.com/app-store/review/guidelines/)

Start with a small set of well-reviewed poses and compare real shoots with and without coaching. Measure first successful capture, cue latency, missed or unwanted auto captures, and how often an unclear guide falls back to manual mode. For ranking, compare suggested frames against what users actually choose. Evaluate pose alignment and technical image quality while leaving appearance judgments to the user. Core coaching, capture, and ranking should stay available offline.

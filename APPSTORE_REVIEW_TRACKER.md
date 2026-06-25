# Teikme App Store Pre-Review Tracker

This file is owned by App Store pre-review agents.

## Agent Roles

- `*_test_appstore`: pre-review QA only. Record App Store review risks and evidence here. Do not modify production code.
- `*_fix_appstore`: repair App Store review risks after they are confirmed.
- App Store pre-review work must not be mixed with UI or BPM agents. Findings from `*_test_appstore` go only to `*_fix_appstore`.

## Source Baseline

- Apple App Review Guidelines: https://developer.apple.com/app-store/review/guidelines/
- Key review areas for this project:
  - App completeness: no placeholder text, empty content, temporary content, obvious crashes, or incomplete flows.
  - Beta/testing wording: no public App Store build should look like a beta/demo/test-only build.
  - Metadata/readiness: app behavior should match App Store description/screenshots/review notes.
  - User-generated content: feed/comment/chat/community features need reporting, blocking, and moderation-facing behavior.
  - Privacy/account: privacy policy access, data collection clarity, login necessity, and in-app account deletion.
  - Payments/virtual items: local diamonds/wallet must not imply real purchasable IAP unless properly implemented and documented.
  - Safety/legal: no offensive content, dangerous instructions, misleading AI claims, or third-party/watermarked assets that violate rights.

## Status Legend

- `[ ]` Open risk.
- `[~]` Fixed by repair agent, waiting for App Store QA re-check.
- `[x]` Accepted by App Store QA.
- `[i]` Information / note only.

## Pre-Review Findings

- [ ] Open risk: App still exposes prototype/test-build wording in public legal screens.
  - evidence: `/Users/teamb01/Desktop/Teikme/Teikme/App/Main.swift:2363` exposes `User Agreement` and `Privacy Agreement` from Settings; `/Users/teamb01/Desktop/Teikme/Teikme/App/Main.swift:2461-2465` shows both screens with the same body text: `This local prototype... No backend, payment platform, AI provider, IM provider or RTC provider is connected in this build.`
  - risk: Apple may treat this as a beta/prototype/test-only build and as non-production legal content under App Review Guideline 2.1 App Completeness and privacy/account expectations.
  - suggested fix: `*_fix_appstore` should replace the placeholder/prototype agreement body with real production Terms/EULA and Privacy Policy text or working external links, and remove all public `local prototype`, `this build`, and provider-not-connected wording.

- [ ] Open risk: Wallet, diamonds, Recharge, and USD price packages look like real in-app purchases but are only locally simulated.
  - evidence: `/Users/teamb01/Desktop/Teikme/Teikme/App/Main.swift:72-74` seeds `walletBalance`; `/Users/teamb01/Desktop/Teikme/Teikme/App/Main.swift:1471-1479` spends 300 balance for AI generation; `/Users/teamb01/Desktop/Teikme/Teikme/App/Main.swift:1564-1568` shows a `Recharge` button; `/Users/teamb01/Desktop/Teikme/Teikme/App/Main.swift:1676-1680` lists packages from `$0.99` to `$99.99`; `/Users/teamb01/Desktop/Teikme/Teikme/App/Main.swift:1719-1721` presents `Recharge Simulated` and updates balance locally.
  - risk: Apple may interpret this as selling consumable digital currency without StoreKit/In-App Purchase implementation, creating App Review Guideline 3.1.1 payment/IAP risk and 2.1 incomplete purchase-flow risk.
  - suggested fix: `*_fix_appstore` should either implement real StoreKit products with App Store Connect IAP metadata and restore/receipt handling, or remove/disable all USD prices, Recharge copy, and purchasable virtual-currency affordances before submission.

- [ ] Open risk: AI CarFit claims real AI image generation while the result is static/local and the legal screen says no AI provider is connected.
  - evidence: `/Users/teamb01/Desktop/Teikme/Teikme/App/Main.swift:1339-1391` describes AI CarFit generating a realistic customized image; `/Users/teamb01/Desktop/Teikme/Teikme/App/Main.swift:1441-1444` pre-fills UITextViews with prompt-like placeholder text as actual text; `/Users/teamb01/Desktop/Teikme/Teikme/App/Main.swift:1488-1492` displays `Here is the generated preview...` using static asset `onboarding_hero_clean`; `/Users/teamb01/Desktop/Teikme/Teikme/App/Main.swift:2464` says no AI provider is connected.
  - risk: Apple may view the AI flow as misleading, incomplete, or not matching represented functionality; the pre-filled text can also look like placeholder/sample content.
  - suggested fix: `*_fix_appstore` should connect the advertised AI generation flow, clearly label it as a local preview if intentionally non-AI, or remove generation claims/costs; placeholder prompts should be implemented as placeholders, not editable body text.

- [ ] Open risk: Video call screen contains explicit placeholder copy and no real RTC/camera flow.
  - evidence: `/Users/teamb01/Desktop/Teikme/Teikme/App/Main.swift:1847-1959` exposes a video button from chat; `/Users/teamb01/Desktop/Teikme/Teikme/App/Main.swift:3025-3033` opens `VideoCallViewController` with visible text `Local preview placeholder`; `/Users/teamb01/Desktop/Teikme/Teikme/App/Info.plist:1-35` contains no camera or microphone usage descriptions.
  - risk: The visible placeholder copy is a direct App Completeness risk; if the submitted app claims video/voice calling, Apple may also flag missing `NSCameraUsageDescription`/`NSMicrophoneUsageDescription` or a feature/permission mismatch.
  - suggested fix: `*_fix_appstore` should remove placeholder copy and either implement the call with proper permission strings and production behavior, or remove/hide video-call affordances from the App Store build.

- [ ] Open risk: Voice-room microphone UI toggles locally without permission copy or real voice behavior.
  - evidence: `/Users/teamb01/Desktop/Teikme/Teikme/App/Main.swift:1962-2029` shows `RideChat Rooms`, static messages, and a mic button that only toggles local state/color; `/Users/teamb01/Desktop/Teikme/Teikme/App/Info.plist:1-35` has no `NSMicrophoneUsageDescription`.
  - risk: If this is presented as voice/chat functionality, Apple may consider it incomplete; if microphone capture is later wired without plist text, the app can crash on permission access or be rejected for missing purpose strings.
  - suggested fix: `*_fix_appstore` should either implement real voice-room behavior with `NSMicrophoneUsageDescription` and safety/moderation controls, or remove/relabel the mic affordance so it is not represented as a live audio feature.

- [ ] Open risk: UGC comments can be created but individual comments lack report/block/moderation actions.
  - evidence: `/Users/teamb01/Desktop/Teikme/Teikme/App/Main.swift:2496-2679` implements a Comments sheet with existing comments and `Input Comment` send behavior; comment cards at `/Users/teamb01/Desktop/Teikme/Teikme/App/Main.swift:2582-2620` contain avatar/name/message only and no report/block action.
  - risk: Apple App Review Guideline 1.2 expects UGC apps to provide reporting/blocking and moderation-oriented behavior; post/chat-level report buttons exist, but comment-level abusive UGC has no obvious reporting or blocking path.
  - suggested fix: `*_fix_appstore` should add visible report/block actions for comments or a clearly reachable moderation path from each UGC surface, and ensure reported content/users are handled consistently.

- [ ] Open risk: Report/block implementation is hard-coded/local and does not actually filter the reported user across the app.
  - evidence: `/Users/teamb01/Desktop/Teikme/Teikme/App/Main.swift:2903-2997` stores reports locally and always blocks/reports `Nolly`; `/Users/teamb01/Desktop/Teikme/Teikme/App/Main.swift:2486-2489` shows a blocklist but empty state only; message/profile/comment surfaces still render hard-coded users/content regardless of `restrictedMembers`.
  - risk: Apple may consider moderation controls superficial because blocking/reporting does not appear to remove content, prevent contact, or send moderation records anywhere.
  - suggested fix: `*_fix_appstore` should pass the real target user/content into report/block flows, filter blocked users from feed/messages/comments/profiles, and clarify/report moderation handling in production storage or backend notes.

- [ ] Open risk: Several generic list pages expose non-functional rows that look like incomplete flows.
  - evidence: `/Users/teamb01/Desktop/Teikme/Teikme/App/Main.swift:3005-3018` creates `Ride Group` and `Create Group Chat` screens through `BasicListViewController`; `/Users/teamb01/Desktop/Teikme/Teikme/App/Main.swift:3140-3182` renders rows as labels only, so items like `Create Group Chat`, `Mute Notifications`, `Leave Room`, and `Create` are not actionable.
  - risk: Apple may flag these as unfinished generic list pages or dead-end flows under Guideline 2.1 App Completeness.
  - suggested fix: `*_fix_appstore` should implement these row actions, remove unreachable/inactive rows, or replace them with production-ready informational states that do not imply unavailable functionality.

- [ ] Open risk: Create Post form has placeholder/sample copy and non-functional upload/category controls.
  - evidence: `/Users/teamb01/Desktop/Teikme/Teikme/App/Main.swift:2178-2204` shows an upload tile with a plus icon and a text view prefilled with example brand text; `/Users/teamb01/Desktop/Teikme/Teikme/App/Main.swift:2201` labels the section `copywriter`; `/Users/teamb01/Desktop/Teikme/Teikme/App/Main.swift:2212-2223` shows category chips and `POST`, but `/Users/teamb01/Desktop/Teikme/Teikme/App/Main.swift:2290` only pops the view without creating content.
  - risk: Visible sample/placeholder text, copywriter terminology, inactive upload/category controls, and a POST action that does not post can be considered incomplete or misleading.
  - suggested fix: `*_fix_appstore` should implement post creation/upload/category behavior or remove the flow; replace `copywriter` and prefilled examples with production labels/placeholders.

- [ ] Open risk: Account deletion only clears a subset of local state and the privacy/legal text is not a real policy.
  - evidence: `/Users/teamb01/Desktop/Teikme/Teikme/App/Main.swift:2381-2384` provides `Log Out` and `Delete Account`; `/Users/teamb01/Desktop/Teikme/Teikme/App/Main.swift:2430-2440` delete only resets login, wallet, and blocked users; `/Users/teamb01/Desktop/Teikme/Teikme/App/Main.swift:2461-2467` uses the same prototype body for Privacy Agreement/User Agreement.
  - risk: Apple may reject if account deletion is incomplete or if privacy/terms are placeholders, especially where UGC, messages, wallet, and reports are represented in-app.
  - suggested fix: `*_fix_appstore` should make deletion comprehensive for all locally stored app data and any backend data if added, update the confirmation copy, and provide a real Privacy Policy/Terms/EULA.

## Current Count

- Open: 10
- Fixed waiting QA: 0
- Accepted: 0
- Info: 0

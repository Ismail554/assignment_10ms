# AI Prompts & Context Log — 10 Minutes School

This log records the prompts used to build the **10 Minutes School** notice board in chronological order, along with what each step produced and how it was verified, as requested in [`Assessment Brief.md`](Assessment%20Brief.md).

> **How AI was used:** I used AI as a pair-programming tool for initial scaffolding, UI/motion polish, read-only audits, and widget test coverage. Every change was reviewed against the brief's architecture boundaries (`features/<name>/{data,domain,presentation}`, no `data/` imports in presentation, theme-driven tokens, and zero hard-coded user text) and verified locally with `dart format`, `flutter analyze`, `flutter test`, and iOS Simulator runs.

---

## Prompt 1 — Project Scaffold & Clean MVVM Setup

```text
Using my `flutter-clear-architecture` and `init_practice` conventions, set up
a new Flutter (Dart 3) project for the brief in `docs/Assessment Brief.md`.

Please organize it cleanly before we build any features:
- Feature-first MVVM under `features/<name>/{data,domain,presentation}`, making
  sure presentation never imports the data layer.
- Dependencies: `flutter_riverpod` with `riverpod_annotation` codegen, `go_router`,
  `dio`, `freezed`, `easy_localization` (English and Bangla), and
  `shared_preferences`.
- Core setup: app shell with `go_router`, `AppColors` / `AppSpacing` / `AppTheme`
  using the brief's palette (`#0891B2`, `#E6F6FA`, `#0F2530`, `#E5484D`) in both
  light and dark modes, persisted theme mode controller, `en.json` / `bn.json`
  bootstrapped, and `analysis_options.yaml` set to a 120-character page width.

Keep user-facing text out of Dart code and verify `flutter analyze` passes cleanly.
```

**Outcome & Verification:**
- Scaffolded `lib/main.dart`, `lib/app/app.dart`, `lib/core/app_providers.dart`, `lib/core/theme/{app_colors,app_theme}.dart`, `assets/translations/{en,bn}.json`, and `assets/mock/notices.json`.
- Confirmed `flutter analyze` passed with zero issues.

---

## Prompt 2 — Notices Screen UI & Required States

```text
Build the Notices screen closely following the wireframes in
`docs/Assessment Brief.md` (default list, notice expanded in place, and failed
save rollback).

Design & UX expectations:
- Calm, scannable hierarchy where unread notices stand out without relying on
  colour alone (bold title, "New" indicator, full-contrast category icon) and
  read notices step back cleanly.
- Header with unread count badge, "Mark all read" action, and a Settings & Debug
  bottom sheet for language (EN/BN), appearance (Light/Dark), and mock debug
  toggles.
- Filter bar with `All` and `Unread` (with badge) plus bonus category chips
  (`Exams`, `Classes`, `General`).
- Tapping a notice expands its body directly inside the card rather than opening
  a separate detail screen.
- All required screen states: skeleton placeholders while loading, friendly empty
  views ("You're all caught up" on Unread), and a clear error state with Retry.

Use only theme colors/spacing and localized strings from `en.json` / `bn.json`.
```

**Outcome & Verification:**
- Built `NoticesView`, `NoticesHeader`, `NoticeFilterBar`, `NoticeCard`, `NoticeSkeletonList`, `NoticeStateView`, and `NoticeOptionsSheet`.
- Checked static rules: no `/data/` imports in `presentation/`, no color literals outside `lib/core/theme/`, and matching keys across `en.json` and `bn.json`.

---

## Prompt 3 — Mock Dio Layer, Local Persistence & Edge Cases

```text
Implement the mock network and state layer the way we handle production APIs,
covering failure and concurrency edge cases cleanly:

- Create a custom Dio `HttpClientAdapter` (`MockNoticeAdapter`) backed by
  `assets/mock/notices.json` (12 notices in English and Bangla) with a 5-second
  load delay and a 500 ms save delay so loading states are clearly observable.
- Support `GET /notices`, `GET /notices?filter=unread`, `POST /notices/{id}/read`,
  and `POST /notices/read-all` matching the brief's exact JSON shapes.
- Keep read flags in memory inside the adapter and persist them in
  `SharedPreferences` so read state survives full app restarts.
- Map `DioException`s to typed `NoticeFailure` values in `NoticeRepositoryImpl`
  so raw errors never leak into the UI, and probe real connectivity so turning
  off the internet triggers the offline error state.
- Hook up deterministic debug switches (fail next load once, fail next save once,
  force empty list, reset local read state).
- Implement optimistic mark-as-read on expand and "Mark all read" with clean
  rollback + a Retry snackbar on failure, double-tap protection, and pull to
  refresh.
- Write widget tests for initial load & expand, Unread + Mark all read caught-up
  state, failed save rollback + Retry, and failed load + Retry.
```

**Outcome & Verification:**
- Implemented `Notice` (`freezed`), `NoticeRepository`, `NoticeRepositoryImpl`, `MockNoticeAdapter`, `NoticesViewModel`, and initial tests in `test/widget_test.dart`.
- All 4 initial widget tests passed.

---

## Prompt 4 — Read-Only Audit Against the Brief

```text
Do a thorough check of the whole project against `docs/Assessment Brief.md`
without modifying any code yet. Walk through all states (loading, empty, error,
rollback, persistence), architecture boundaries, localization coverage, and
deliverables, and flag any bugs, edge cases, or missing submission items.
```

**Outcome & Verification:**
- The audit confirmed the core flows and caught four concrete gaps:
  1. Missing `<uses-permission android:name="android.permission.INTERNET"/>` in `android/app/src/main/AndroidManifest.xml` (which would cause release APKs to fail the connectivity check).
  2. Hard-coded `AM`/`PM` and ASCII digits on `NoticeCard` timestamps when switched to Bangla.
  3. Potential race if `Mark all read` was triggered while an individual notice save was still in flight.
  4. Pending submission deliverables (organized git history, complete `README.md`, prompts log, screenshots, and screen recording).
- Added the `INTERNET` permission to the main Android manifest and set up the initial commit.

---

## Prompt 5 — Motion Polish, Swipe Read/Unread with Undo & Smooth Theme/Language Switch

```text
Using `/flutter-motion-ui`, elevate the micro-interactions and transitions across
the notice board while tightening the edge cases from the audit:

- Add shared `AppMotion` duration/curve tokens and respect OS reduced-motion
  (`MediaQuery.maybeDisableAnimationsOf`).
- Add left/right horizontal swipe on `NoticeCard` to toggle read/unread with an
  Undo snackbar (adding `POST /notices/{id}/unread` in the mock adapter and
  repository) and rollback + Retry on save failure.
- Guard `markAllAsRead` while any individual notice save is in flight, and
  localize AM/PM plus Bangla numerals (`০–৯`) in timestamps and badges.
- Animate badge counts (`RollingCount`), language text swaps (`AnimatedSwapText`),
  staggered card entrance, chip selection, and shimmer loading.
- Make Light ↔ Dark theme transitions smooth across both `MaterialApp.router`
  and the open bottom sheet (replacing the static sheet background and static
  buttons with an animated container and sliding segmented pills), and animate
  English ↔ Bangla switches in place without closing the sheet.
- Add widget tests covering swipe + Undo, swipe-unread failure rollback + Retry,
  and switching to Dark mode + Bangla inside the sheet.
```

**Outcome & Verification:**
- Added `AppMotion`, `AnimatedSwapText`, `RollingCount`, `StaggeredSlideFade`, `localizeDigits`, `markAsUnread`, and `_SlidingSegmentToggle`.
- The new Bangla sheet test exposed a real `No MaterialLocalizations found` crash when switching to `bn` (because `package:material_ui`'s default delegate only supports `en`). Fixed in `lib/app/app.dart` by including `...GlobalMaterialLocalizations.delegates` exported by `material_ui`.
- Verified 7/7 widget tests passed with zero localization warnings.

---

## Prompt 6 — Brand Splash Screen & Custom Route Transition

```text
Use `assets/images/ms_logo.png` to build an animated splash screen with
`/flutter-motion-ui` and add a smooth screen transition into `NoticesView`. If
we need SVG for part-by-part motion animation, let's convert or handle it
cleanly without losing crispness.
```

**Outcome & Verification:**
- Inspected `assets/images/ms_logo.png` (`330×92` RGBA): confirmed clean transparent vertical gaps separating `"1"`, `"0"` + red accent, and `"MINUTE SCHOOL"`, with only two solid colors (`#231F20` and `#EB2026`). Kept the original PNG clipped into 3 segments plus a `ColorFilter.matrix` (`AppColors.darkLogoFilter`) for dark mode—preserving exact brand letterforms without lossy SVG auto-tracing or adding `flutter_svg`.
- Built `AnimatedMsLogo` and `SplashView` (intentionally leaving notices un-fetched until `/notices` mounts so the 5s skeleton loading state stays intact), wired via `GoRouter` `CustomTransitionPage` in `lib/app/app.dart`.
- Reduced-motion widget tests caught a `RenderAnimatedSize` mutation assertion under `Duration.zero` and a synchronous `AnimationController.value = 1.0` listener call during `didChangeDependencies`. Fixed both cleanly and reached 9/9 passing tests.

---

## Prompt 7 — Tap Feedback Refinement & Home Screen Rebuild Isolation

```text
Two refinements on the notice board:
1. Remove the Material water-drop ripple on tap in `NoticeCard` while keeping the
   subtle press-scale feedback.
2. Apply `/flutter-motion-ui` to `NoticesView` so rebuilds stay tightly scoped
   and state/filter changes feel fluid—match the loading skeleton to the filter
   bar + card layout, animate item insertion/removal on the Unread filter, and
   use directional transitions between filter chips.
```

**Outcome & Verification:**
- Disabled the ripple via `NoSplash.splashFactory` and transparent splash/highlight/hover colors on `NoticeCard`'s `InkWell`.
- Updated `NoticeSkeletonList` with 5 chip placeholders above the 5 card placeholders, added `AnimatedNoticeList` (`AnimatedList`) for `Unread` removals and Undo/rollback re-insertions, and split `NoticesView` into `.select(...)`-scoped widgets (`_NoticesHeaderSection`, `_NoticeFilterSection`, `_NoticesContentSection`, `_NoticeListItem`) with shared-axis load/error/empty/data transitions and a 2px header progress bar during `Mark all read`.
- Added tests for skeleton-to-list reveal and `Unread` swipe removal + Undo re-insertion (11/11 tests passing).

---

## Prompt 8 — 60 FPS Performance Tuning, Simulator Screenshots & Demo Video

```text
The app still feels slightly laggy during animations on the phone, and I'd like
the 30-second demo video and screen captures recorded on the iPhone simulator.
Please profile and eliminate the animation jank so both the live app and the
captured ~30s recording run smoothly and showcase every animation cleanly.
```

**Outcome & Verification:**
- Eliminated runtime animation overhead:
  - `NoticeSkeletonList`: built the static chip/card layout once as `AnimatedBuilder.child` under a single `RepaintBoundary` + `ShaderMask`.
  - `NoticeCard`: added `RepaintBoundary` per card and consolidated expand/collapse + chevron rotation onto one `AnimationController`.
  - `AnimatedMsLogo` & `SplashView`: switched per-frame `Opacity` + `Transform` builders to compositor-friendly `FadeTransition`, `ScaleTransition`, `SlideTransition`, and `RotationTransition` with `RepaintBoundary`.
  - `MyApp`: cached `AppTheme.light` and `AppTheme.dark` by `(locale.languageCode, MediaQuery.sizeOf(context))` so theme switches skip rebuilding `GoogleFonts` styles.
- Captured and visually inspected all 8 iPhone 18 Pro simulator screenshots (`docs/media/01_splash.png`..`08_dark_bangla.png`).
- Fixed the recording loop's sleep overhead with vsync-paced pumping and `timedDrag` gestures, producing a crisp 60 fps recording ([`docs/media/notice_101_demo.mp4`](docs/media/notice_101_demo.mp4), `28.6s`, `588×1280` H.264, `1.6 MB`), verified via `ffprobe` and keyframe inspection.

---

## Prompt 9 — Final Polish, Branding Alignment & Deliverables

```text
Update the app title everywhere from "Notice 101" to "10 Minutes School" ("১০ মিনিট
স্কুল" in Bangla), streamline `README.md` so it's short, well-organized, and
showcases the screenshots and demo video right at the top, and make sure this
prompts log reads naturally and accurately for an interview assessment.
```

**Outcome & Verification:**
- Updated `app_title` in `assets/translations/{en,bn}.json`, `test/widget_test.dart`, `README.md`, and `docs/AI_PROMPTS.md`.
- Rewrote `README.md` with the 60 fps demo video and 2×4 screenshot gallery at the top, compact run/verify tables, key decisions, tradeoffs, and AI usage log.
- Verified `dart format --output=none --set-exit-if-changed lib test`, `flutter analyze` (0 issues), `flutter test` (11/11 passed), and clean git commit history.

# 10 Minutes School

A single-screen, bilingual (**English** & **Bangla**) student notice board built with **Flutter**, **Dart 3**, `flutter_riverpod`, `go_router`, `dio`, `freezed`, and `easy_localization`.

[▶ Demo Video (`28.7s`, 60 fps)](docs/media/notice_101_demo.mp4) · [Quick Start](#quick-start) · [AI Prompts Log (`docs/AI_PROMPTS.md`)](docs/AI_PROMPTS.md)

---

## Demo Showcase

> **🎬 30-Second Screen Recording:** **[`docs/media/notice_101_demo.mp4`](docs/media/notice_101_demo.mp4)** 

<table>
  <tr>
    <td align="center"><b>1. Brand Splash</b><br/><a href="docs/media/01_splash.png"><img src="docs/media/01_splash.png" width="190" alt="Brand Splash"/></a></td>
    <td align="center"><b>2. Notices List</b><br/><a href="docs/media/03_notices_list.png"><img src="docs/media/03_notices_list.png" width="190" alt="Notices List"/></a></td>
    <td align="center"><b>3. Expanded in Place</b><br/><a href="docs/media/04_notice_expanded.png"><img src="docs/media/04_notice_expanded.png" width="190" alt="Notice Expanded in Place"/></a></td>
    <td align="center"><b>4. Dark Mode & Bangla</b><br/><a href="docs/media/08_dark_bangla.png"><img src="docs/media/08_dark_bangla.png" width="190" alt="Dark Mode and Bangla"/></a></td>
  </tr>
</table>

<details>
<summary><b>📱 View All App States (5s Skeleton, Rollback, Empty & Error)</b></summary>

<table>
  <tr>
    <td align="center"><b>Loading Skeleton (5s)</b><br/><a href="docs/media/02_loading_skeleton.png"><img src="docs/media/02_loading_skeleton.png" width="190" alt="Loading Skeleton"/></a></td>
    <td align="center"><b>Save Failed Rollback</b><br/><a href="docs/media/05_save_failed_rollback.png"><img src="docs/media/05_save_failed_rollback.png" width="190" alt="Save Failed Rollback"/></a></td>
    <td align="center"><b>Unread Caught-Up</b><br/><a href="docs/media/06_empty_caught_up.png"><img src="docs/media/06_empty_caught_up.png" width="190" alt="Empty Caught Up"/></a></td>
    <td align="center"><b>Error + Retry</b><br/><a href="docs/media/07_error_state.png"><img src="docs/media/07_error_state.png" width="190" alt="Error State"/></a></td>
  </tr>
</table>

</details>

---

## Quick Start

```bash
flutter pub get
flutter run
flutter analyze
dart format --output=none --set-exit-if-changed lib test
flutter test
```

Latest stable **Flutter** & **Dart 3** · `11/11` widget tests pass · codegen files are checked in (`dart run build_runner build --delete-conflicting-outputs` if needed).

---

<details>
<summary><b>🧪 Verify Every State (Settings & Debug Sheet)</b></summary>

Open the **Settings & Debug** sheet via the top-right tune icon:

| State | Trigger | Expected |
| --- | --- | --- |
| **Loading (5s)** | Launch / Retry / pull to refresh | Chip & card shimmer stays ~5s before revealing notices |
| **Empty (All)** | Toggle **Force empty list** | `"No notices yet"` empty view |
| **Empty (Unread)** | **Unread** chip → **Mark all read** (or swipe remaining) | Smooth removal → `"You're all caught up"` |
| **Error + Retry** | Turn off internet (or **Fail next load (once)** + refresh) | `"Couldn't load notices"` + **Retry** recovers |
| **Rollback + Retry** | **Fail next save (once)** → tap/swipe notice or **Mark all read** | Reverts to prior state + **RETRY** snackbar |
| **Swipe + Undo** | Swipe any notice left or right | Toggles read/unread + **UNDO** snackbar |
| **Restart Persistence** | Mark read, kill app, relaunch | Read flags persist via `SharedPreferences` (**Reset** in sheet) |
| **Light/Dark & EN/BN** | Toggle **Light/Dark** and **English/বাংলা** | Theme, text, and Bangla numerals (`০–৯`) morph smoothly |

</details>

<details>
<summary><b>🏗️ Key Decisions, What Was Cut & With More Time</b></summary>

### Key Decisions
- **Feature-First MVVM:** `lib/features/{notices,splash}/{data,domain,presentation}`; presentation never imports `data/`, and all colours/spacing come from `AppColors`, `AppTheme`, and `AppSpacing` (`#0891B2`, `#E6F6FA`, `#0F2530`, `#E5484D`).
- **Dio Mock API + Persistence:** `MockNoticeAdapter` (`HttpClientAdapter`) serves [`assets/mock/notices.json`](assets/mock/notices.json) (5s load / 500ms save), keeps read state in memory + `SharedPreferences`, checks connectivity (`dns.google` + `INTERNET` permission), and exposes deterministic `MockDebug` toggles.
- **Optimistic Updates & Concurrency Guards:** `savingIds` blocks double-taps and `isMarkingAllRead` blocks single-vs-bulk races; failures roll back cleanly and emit a one-shot `RollbackAction` for the **Retry** snackbar.
- **Bangla Support with `material_ui`:** Paired `context.localizationDelegates` with `GlobalMaterialLocalizations.delegates` in [`lib/app/app.dart`](lib/app/app.dart) so `bn` modal sheets never lack `MaterialLocalizations`, alongside localized AM/PM and Bangla numerals.
- **60 FPS Motion & Reduced-Motion Safety:** Isolated repaints (`RepaintBoundary`), single-pass `ShaderMask` skeleton, single-controller `NoticeCard`, clipped `ms_logo.png` splash + `ColorFilter.matrix` dark mode, cached `ThemeData`, and `AnimatedSize` bypass when `reduceMotion` is on.

### What Was Cut
- **Attachment Chip Bonus:** Omitted because starter mock notices have no attachment URLs.
- **Web Offline Probe:** Connectivity check uses `dart:io` `InternetAddress.lookup` targeting mobile.
- **`kDebugMode` Gate:** Debug toggles stay accessible in **Settings & Debug** for release-build verification.

### With More Time
- Add optional `attachment_url` chips (`url_launcher`) and client-side notice search.
- Use a cross-platform connectivity abstraction for Web and queue failed mutations for auto-retry.
- Add golden screenshot tests across Light/Dark + EN/BN and physical-device integration tests.

</details>

<details>
<summary><b>🤖 AI Usage Log & Test-Driven Fixes</b></summary>

AI assisted with scaffolding, motion implementation, edge-case auditing, and widget tests; all outputs were reviewed, formatted, analyzed, and verified against `11/11` tests.

- **Key manual/test-driven fixes:** added `INTERNET` permission in [`android/app/src/main/AndroidManifest.xml`](android/app/src/main/AndroidManifest.xml) for release builds, added `GlobalMaterialLocalizations.delegates` for Bangla sheets, guarded `AnimatedSize`/`SplashView` for `reduceMotion`, fixed `markAllAsRead` concurrency, and tuned animations to 60 fps.
- **All prompts one by one:** **[`docs/AI_PROMPTS.md`](docs/AI_PROMPTS.md)**

</details>

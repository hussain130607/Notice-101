# Notice 101

A calm, bilingual (English / বাংলা) notice board on a single screen. Students see notices, unread ones stand out, and tapping a notice opens it **in place** and marks it read straight away. If the save fails, the change rolls back kindly with a Retry.

Built with Flutter 3.50 (stable) and Dart 3.14 for the 10 Minute School *Junior Product Engineer (Flutter)* assessment.

| Notices | Opened in place | Save failed (rollback) | Loading | Empty | Error |
|---|---|---|---|---|---|
| ![](docs/screenshots/02_notices.png) | ![](docs/screenshots/03_notice_opened_in_place.png) | ![](docs/screenshots/04_save_failed_rollback.png) | ![](docs/screenshots/01_loading_skeleton.png) | ![](docs/screenshots/12_empty_state.png) | ![](docs/screenshots/13_error_state.png) |

| Unread filter | All caught up | Swipe + Undo | বাংলা | Dark mode | Settings & Demo controls |
|---|---|---|---|---|---|
| ![](docs/screenshots/05_unread_filter.png) | ![](docs/screenshots/06_all_caught_up.png) | ![](docs/screenshots/07_swipe_with_undo.png) | ![](docs/screenshots/08_bangla.png) | ![](docs/screenshots/09_dark_mode.png) | ![](docs/screenshots/10_settings_and_demo_controls.png) |

🎬 **30-second screen recording:** [`docs/demo.mp4`](docs/demo.mp4)

---

## How to run

```bash
flutter --version          # 3.50.x stable (Dart 3.14)
flutter pub get
dart run build_runner build   # optional: generated files are committed
flutter run                   # Android, iOS or Chrome
```

Checks:

```bash
flutter analyze                                   # no issues
dart format --set-exit-if-changed lib test integration_test
flutter test                                      # unit + widget + layout tests
flutter test integration_test                     # on a phone/emulator
```

CI (`.github/workflows/ci.yml`) runs all of the above on every push and uploads a release APK as a build artifact.

### Seeing the three states

| State | How |
|---|---|
| **Loading** | Just open the app. The mock API answers after **5 seconds**, and the skeletons stay up for the whole time (a widget test checks they are still there at 4.9 s). |
| **Empty** | Set `kServeMockNotices = false` in [`mock_notice_server.dart`](lib/features/notices/data/datasources/mock_notice_server.dart) (or comment out the response line there, as the brief says), **or** use *Settings → Demo controls → Empty API response* and *Reset demo data*. |
| **Error** | **Turn off Wi-Fi/data** and pull to refresh or reopen the app: before every call the mock API checks the real connection. Turn the internet back on and tap **Retry**. Or use *Demo controls → Simulate offline* / *Fail next load*. |
| **Rollback** | *Demo controls → Fail next save*, then open an unread notice: it flips back to unread and a snackbar offers **RETRY**. |

There are no random errors: each "fail next" switch fails exactly one request, then turns itself off.

---

## What the brief asked for → where it is

| Requirement | Implementation |
|---|---|
| Fetch through a repository from a mock API (local JSON, 5 s) | `NoticeRepository` (domain) → `NoticeRepositoryImpl` → `NoticeRemoteDataSource` (Dio) → `MockNoticeAdapter` (a Dio `HttpClientAdapter`) → `MockNoticeServer` reading `assets/mock/notices.json` |
| `GET /notices`, `?filter=unread`, `POST /notices/{id}/read`, `POST /notices/read-all` | All four in `MockNoticeServer`, with the brief's response shapes. Read flags live in memory, so the next GET returns the new state. |
| All / Unread chips, unread badge, pull to refresh | `NoticesHeader`, `FilterPill`, `UnreadBadge` (animated count), `RefreshIndicator` |
| Optimistic mark-as-read on open + Mark all read, with rollback, double-tap safe | `NoticesController`: updates first, saves after, restores exactly what it changed on failure. An in-flight map ignores repeat taps. Unit-tested. |
| Expand in place, no detail screen | `NoticeCard` with `AnimatedSize`; one card open at a time |
| Read state survives restart | `NoticeLocalDataSource` (shared_preferences). The mock server also starts from these flags. |
| Unread obvious without colour alone | "● New" label (text + shape), heavier title weight, read cards fade to 62 % opacity, and screen-reader labels start with "Unread"/"Read" |
| Failed save rolls back kindly, no raw error | Card returns to unread, the badge counts back up, and the snackbar says "Couldn't mark as read" with **RETRY**. Errors are mapped to domain `NoticeFailure`s and never shown as text. |
| Skeletons, friendly Unread empty view | Shimmer skeletons shaped like the cards; "You're all caught up" with a *Show all notices* button |
| Loading / Empty / Error states | As in the wireframes, each with its own widget and tests |
| 12 notices in English and Bangla | `assets/mock/notices.json` (the 5 from the brief, typos fixed, plus 7 fictional ones) |
| Stack: flutter_riverpod + riverpod_annotation codegen, go_router, dio, freezed | ✔ (Riverpod 3, riverpod_generator 4, freezed 4, go_router 18, dio 5) |
| `features/<name>/{data,domain,presentation}`; screens never import data | ✔, and `test/unit/architecture_test.dart` fails the build if someone breaks it |
| easy_localization, no hard-coded user text | `assets/translations/{en,bn}.json`; a test checks both files have the same keys and that widgets contain no literal text |
| Colours and spacing from the theme; light and dark | `AppColors` and `AppSpacing` `ThemeExtension`s; no hex values or magic paddings in widgets |
| Bonus: category chips, swipe with undo, attachment chip | ✔ all three |

## Extras

- **Glassmorphism done carefully.** Frosted header and sheets use `BackdropFilter`. Cards get their glass look from a translucent fill over a softly drifting, pre-blurred background, so there is no per-row blur (that is costly on budget Android phones).
- **Press feedback:** every card lifts a few pixels with a deeper shadow while pressed, with a light haptic tick.
- **Search** across titles and bodies in both languages.
- **Reading progress** ("5 of 12 read") with an animated bar under the title.
- **Bangla digits** in counts and times (৭, ২ ঘণ্টা আগে), and Hind Siliguri for Bangla next to Plus Jakarta Sans for Latin text.
- **Deep link** `/notices/:id` opens the board with that notice expanded (go_router).
- **Demo controls** in Settings: fail next load/save, empty response, simulate offline, real-network check, API delay (0.5 / 2 / 5 s), and reset.
- **Accessibility:** semantic labels and hints on every card, *reduce motion* respected (looping animations stop), and layouts tested at 1.3× text size.
- **Relative times use the server clock** (`server_time`), and the mock shifts its fixed dates so "2 h ago" stays true whatever day you open it.

## Architecture

```
lib/
  app/                 bootstrap (composition root), app, router
  core/                theme tokens, glass/pressable/shimmer widgets, debug controls,
                       connectivity probe, preferences, clock, utils
  features/notices/
    domain/            Notice entity (freezed), NoticeRepository interface + provider, failures
    data/              DTOs (freezed + json), mock server + Dio adapter, remote/local sources,
                       NoticeRepositoryImpl, data providers
    presentation/      NoticesController (AsyncNotifier), filter providers, screen, widgets
```

Data flows one way: **Screen → NoticesController → NoticeRepository (interface)**. The domain declares `noticeRepositoryProvider` and throws until it is overridden. `bootstrap.dart` binds it to the data implementation, and tests bind it to fakes. That is how the screens stay unaware of the data layer.

## Key decisions

1. **Optimistic updates live in the controller, not the widgets.** One place handles update → save → rollback, so the card, the swipe, the "Mark as unread" button and Mark all read share the same rules. An in-flight map prevents double taps and is re-applied if a refresh lands mid-save.
2. **Unread filter is applied on the client.** Switching chips is instant instead of waiting 5 s; the `?filter=unread` endpoint is still implemented and tested. A notice opened while *Unread* is selected stays visible until the filter changes, so it doesn't vanish the moment you open it.
3. **A Dio `HttpClientAdapter` as the mock.** The app talks to a normal Dio client, so a real backend later only means removing the adapter and changing `baseUrl`.
4. **Pull to refresh never wipes the list.** On failure the list stays and a snackbar offers Retry; the full-screen error is only for when there is nothing to show.
5. **5-second delay by default** (the *States* section asks for it; the *Mock API* section says ~0.5 s). Demo controls switch between them.
6. **ISO timestamps in the mock JSON.** The brief's sample uses time-only values (`"09:45:00"`); the parser accepts both, placing time-only values on the server's date.
7. **Riverpod auto-retry is off** (`ProviderScope(retry: ...)`), so errors show the error state instead of silently retrying.
8. **Flutter 3.47+ `material_ui` package.** `package:flutter/material.dart` is deprecated in current stable. The app imports `material_ui` and registers its localization delegates, without which Material widgets crash in Bangla. A test caught that.
9. **Generated files are committed** so the project analyzes and runs right after cloning; CI checks they are up to date.

## Testing

| Suite | What it covers |
|---|---|
| `test/unit` (46) | Controller: optimistic update, rollback, double-tap guard, mark all, refresh during save. Mock server: all endpoints, fail-once switches, offline, persistence. Repository: mapping, local storage, error mapping. Pure logic: time buckets, DTO parsing, filters, Bangla digits. Architecture rules. |
| `test/widget/notice_flows_test.dart` (20) | End-to-end through the real UI and real mock API: 5 s skeleton, empty, offline → error → Retry, open in place + instant badge, rollback + RETRY, mark unread, mark all (with failure), restart persistence, Unread filter + all caught up, category chips, search, swipe + Undo, pull to refresh, Bangla, dark mode, demo controls, deep link, error after a list was shown. |
| `test/widget/responsive_layout_test.dart` (48) | 4 phone sizes (320×568 to 412×915) × English/Bangla × text scale 1.0/1.3: no overflow, header never overlaps the first card, every chip, button and card stays inside the screen; settings sheet, error and empty views too. |
| `integration_test/app_test.dart` (1) | The real app on a device: open, rollback + retry, mark all, caught up, Bangla. |

Screenshots and the recording are produced by `tool/capture/capture.mjs`, which drives the web build in a 390×844 phone viewport and clicks the real buttons.

## What I cut

- Real backend, auth and push notifications (out of scope: mock data only).
- Paging: 12 notices don't need it.
- Per-notice "pin" and share actions.
- A custom app icon and splash screen.

## With more time

- Golden tests for each screen in both themes.
- Offline queue: keep reads made offline and sync them when the connection returns, instead of rolling back.
- Pagination + cursor API shape, and a real repository behind the same interface.
- Group notices by day ("Today", "Yesterday", "This week") with sticky headers.
- Analytics events for open / mark-all / failed save, and crash reporting.
- Screen-reader pass on a real device with TalkBack and VoiceOver.

## AI usage

AI tools were used, as the brief allows. **Every prompt is listed one by one in [`docs/AI_PROMPTS.md`](docs/AI_PROMPTS.md)**, together with how the generated code was reviewed and tested. Nothing was kept without passing `flutter analyze` and the test suites above.

All data is fictional. No real API keys are used.

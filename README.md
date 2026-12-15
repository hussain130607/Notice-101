# Notice 101

[![CI](https://github.com/hussain130607/Notice-101/actions/workflows/ci.yml/badge.svg)](https://github.com/hussain130607/Notice-101/actions/workflows/ci.yml)
![Flutter](https://img.shields.io/badge/Flutter-3.50-02569B?logo=flutter)
![Dart](https://img.shields.io/badge/Dart-3.14-0175C2?logo=dart)

A single-screen notice board for students, in English and Bangla. Unread notices stand out, tapping a notice opens it in place and marks it read immediately, and if saving fails the change is rolled back with an option to retry.

Built as the take-home assessment for the **Junior Product Engineer (Flutter)** role at 10 Minute School.

**Try it on Android:** download the APK from the [latest release](https://github.com/hussain130607/Notice-101/releases/latest).

## Screenshots

| Notices | Opened in place | Save failed | Loading | Empty | Error |
|:---:|:---:|:---:|:---:|:---:|:---:|
| <img src="docs/screenshots/02_notices.png" width="150"> | <img src="docs/screenshots/03_notice_opened_in_place.png" width="150"> | <img src="docs/screenshots/04_save_failed_rollback.png" width="150"> | <img src="docs/screenshots/01_loading_skeleton.png" width="150"> | <img src="docs/screenshots/12_empty_state.png" width="150"> | <img src="docs/screenshots/13_error_state.png" width="150"> |

| Unread filter | All caught up | Swipe + undo | Bangla | Dark mode | Settings |
|:---:|:---:|:---:|:---:|:---:|:---:|
| <img src="docs/screenshots/05_unread_filter.png" width="150"> | <img src="docs/screenshots/06_all_caught_up.png" width="150"> | <img src="docs/screenshots/07_swipe_with_undo.png" width="150"> | <img src="docs/screenshots/08_bangla.png" width="150"> | <img src="docs/screenshots/09_dark_mode.png" width="150"> | <img src="docs/screenshots/10_settings_and_demo_controls.png" width="150"> |

Screen recording (30 s): [`docs/demo.mp4`](docs/demo.mp4)

## Features

**Core (from the brief)**
- Notices fetched through a repository from a mock API that answers after 5 seconds
- All / Unread filter chips and an unread count badge
- Tap to expand a notice in place; it is marked read instantly and the badge counts down
- Optimistic mark-as-read and "Mark all read", both rolled back if the save fails, with a Retry snackbar
- Protection against double taps while a save is in progress
- Read state persists across app restarts
- Skeleton loading, empty, error and "You're all caught up" states
- Pull to refresh
- English and Bangla, light and dark themes

**Bonus**
- Category filter chips
- Swipe to mark read or unread, with undo
- Attachment chip for notices that carry a link

**Additional**
- Search across titles and bodies in both languages
- Reading progress indicator ("5 of 12 read")
- Bangla numerals for counts and relative times
- Deep link `/notices/:id` that opens a specific notice
- Demo controls in Settings to trigger each state on demand
- Frosted-glass header and sheets, and a subtle lift on press

## Getting started

Requirements: Flutter 3.50 (stable), Dart 3.14.

```bash
git clone https://github.com/hussain130607/Notice-101.git
cd Notice-101
flutter pub get
flutter run
```

Generated files (`*.g.dart`, `*.freezed.dart`) are committed. After changing a model or provider, regenerate them with:

```bash
dart run build_runner build
```

Ready-to-install APKs are attached to each [release](https://github.com/hussain130607/Notice-101/releases). CI also builds a release APK on every push (artifact `notice-101-apk` in the **Actions** tab).

## Trying each state

| State | How to see it |
|---|---|
| Loading | Open the app. Skeletons stay visible for the full 5-second mock delay. |
| Empty | Set `kServeMockNotices = false` in `lib/features/notices/data/datasources/mock_notice_server.dart`, or use **Settings → Demo controls → Empty API response**, then **Reset demo data**. |
| Error | Turn off Wi-Fi and mobile data, then pull to refresh or restart. The mock API checks the real connection before every call. Reconnect and tap **Retry**. **Simulate offline** in Demo controls does the same. |
| Rollback | Enable **Fail next save**, then open an unread notice. It returns to unread and a snackbar offers **Retry**. |

Errors never happen at random. Each "fail next" switch fails exactly one request and then turns itself off.

## Architecture

```
lib/
├── app/                  # bootstrap, app widget, router
├── core/                 # theme, shared widgets, debug controls, storage, utils
└── features/
    └── notices/
        ├── domain/       # entities, repository interface, failures
        ├── data/         # DTOs, mock API, data sources, repository implementation
        └── presentation/ # controller, providers, screen, widgets
```

```
NoticesScreen → NoticesController → NoticeRepository (interface)
                                          │
                       NoticeRepositoryImpl ← bound in bootstrap.dart
                       ├── NoticeRemoteDataSource (Dio) → MockNoticeAdapter → MockNoticeServer
                       └── NoticeLocalDataSource (shared_preferences)
```

The domain layer declares `noticeRepositoryProvider` and leaves it unbound. `bootstrap.dart` binds it to the data implementation, and tests bind it to fakes, so the presentation layer never imports the data layer. An architecture test enforces this.

### Mock API

| Call | Response |
|---|---|
| `GET /notices` | `200 { server_time, notices: [...] }` |
| `GET /notices?filter=unread` | Same shape, unread only |
| `POST /notices/{id}/read` | `200 { id, is_read: true }` |
| `POST /notices/{id}/unread` | `200 { id, is_read: false }` (used by swipe) |
| `POST /notices/read-all` | `200 { updated: <count> }` |

It is implemented as a Dio `HttpClientAdapter`, so the app uses an ordinary Dio client. Read flags live in memory, so the next GET reflects a successful save. They are also saved locally and restored on launch.

### Tech stack

| Concern | Package |
|---|---|
| State management | `flutter_riverpod` 3, `riverpod_annotation` + `riverpod_generator` |
| Navigation | `go_router` |
| Networking | `dio` |
| Models | `freezed`, `json_serializable` |
| Localisation | `easy_localization` |
| Storage | `shared_preferences` |
| Links | `url_launcher` |

Fonts: Plus Jakarta Sans (Latin) with Hind Siliguri (Bangla). All colours and spacing come from `ThemeExtension`s in `lib/core/theme`.

## Key decisions

- **Optimistic updates live in the controller.** One place applies the change, saves it and restores exactly what changed on failure. The card tap, swipe, "Mark as unread" and "Mark all read" all share these rules. A map of in-flight saves blocks repeat taps and is re-applied if a refresh arrives mid-save.
- **The Unread filter runs on the client** so switching chips is instant. The `?filter=unread` endpoint is still implemented and tested. A notice opened under the Unread filter stays visible until the filter changes.
- **Pull to refresh keeps the list on failure** and shows a snackbar. The full-screen error appears only when there is nothing to show.
- **5-second default delay**, as the States section requires. It can be lowered to 0.5 s in Demo controls.
- **Timestamps are ISO 8601** in the mock data. The parser also accepts the time-only format from the brief's sample.
- **Riverpod's automatic retry is disabled**, so a failed load shows the error state instead of retrying silently.
- **`material_ui`** replaces the deprecated `package:flutter/material.dart` (Flutter 3.47+), including its localisation delegates for Bangla.
- **Glass effects are used sparingly.** Blur is applied to the header and sheets only. Cards use translucent fills over a pre-blurred background to stay smooth on low-end devices.

## Testing

```bash
flutter analyze
dart format --set-exit-if-changed lib test integration_test
flutter test
flutter test integration_test   # on a device or emulator
```

| Suite | Tests | Covers |
|---|---:|---|
| `test/unit` | 46 | Controller (optimistic update, rollback, double-tap guard, mark all, refresh during save), mock API, repository, parsing, filters, architecture rules |
| `test/widget/notice_flows_test.dart` | 20 | Full user flows through the real UI and mock API |
| `test/widget/responsive_layout_test.dart` | 48 | 4 phone sizes × 2 languages × 2 text scales: no overflow or overlap |
| `integration_test/app_test.dart` | 1 | Main flow on a real device |

CI runs code generation checks, formatting, analysis, all tests and a release APK build.

## Trade-offs

Left out on purpose:
- A real backend, authentication and push notifications (the brief asks for mock data only)
- Pagination, which 12 notices don't need
- Custom app icon and splash screen

With more time:
- Golden tests for each screen in both themes
- An offline queue that syncs reads when the connection returns instead of rolling back
- Grouping by day ("Today", "Yesterday", "This week") with sticky headers
- Analytics and crash reporting
- A TalkBack / VoiceOver pass on physical devices

## AI usage

AI-assisted tools were used during development, as the brief permits. The prompts are listed in [`docs/AI_PROMPTS.md`](docs/AI_PROMPTS.md). All generated code was reviewed and verified with the analyzer and the test suites above.

---

All data in this project is fictional. No real API keys are used.

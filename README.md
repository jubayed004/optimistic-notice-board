# Notice 101

A small notice board on a single screen, built for the 10 Minute School assessment
([brief](docs/BRIEF.md) · [plan](docs/PLAN.md)). Students see notices, and unread ones stand out.
Tapping a notice opens it in place and marks it read at once. If the save fails, the change is
undone and a snackbar offers Retry. The app runs in English and Bangla, in light and dark mode.

## How to run

The project pins **Flutter 3.50.2** (Dart 3.14) with [FVM](https://fvm.app) (`.fvmrc`).

```bash
fvm install                 # once: gets Flutter 3.50.2
fvm flutter pub get
fvm flutter run             # pick a phone or simulator
```

Generated files (`*.g.dart`, `*.freezed.dart`) are committed, so the app runs as is. After you
change a provider, entity or DTO, regenerate them:

```bash
fvm dart run build_runner build -d
```

Checks (all clean or green at every commit):

```bash
fvm flutter analyze
fvm dart format --set-exit-if-changed .
fvm flutter test            # 89 tests: unit, widget, accessibility, architecture
```

Flutter 3.50 moved Material out of `package:flutter`, so widgets import
`package:material_ui/material_ui.dart`.

`connectivity_plus` is held below 7.1: 7.1 and later need Xcode 26 (the iOS 26 SDK) to build
for iOS, and 7.0 builds with Xcode 16.

### Seeing every state

| State | How |
|---|---|
| Loading | Every start. The mock API waits **5 s**, and the skeleton stays up the whole time. |
| Error | Turn the phone's internet off and restart the app; Retry works once it is back on. Or debug switch *Fail the next load once*, then *Reload from scratch*. (Pull to refresh keeps the list on a failure and shows a snackbar instead.) |
| Empty | Debug switch *Empty response*, then *Reload from scratch* (or pull to refresh). Or swap in the commented line in `MockNoticeInterceptor`. |
| "You're all caught up" | **Unread** chip, then **Mark all read**. |
| Save failed (rollback) | Debug switch *Fail the next save once*, then open an unread notice. |

**Debug switches:** in a debug build, **long-press the "Notices" title**. A sheet opens with
*Fail the next load once*, *Fail the next save once*, *Empty response*, *Slow network (5 s)* and
a *Reload from scratch* button.
Turning off *Slow network* drops the delay to 0.5 s. The two "fail" switches are one-shot: they
fire once and turn themselves off, so Retry works straight after. There are no random errors.

## How it is built

```
lib/
  app/        MaterialApp.router, go_router (one route), app_overrides.dart (wiring)
  core/       theme, Dio + mock API, debug switches, storage, relative time, shared widgets
  features/notices/
    domain/        Notice, LocalizedText, NoticeCategory, NoticeFeed, Failure, NoticeRepository
    data/          DTOs (freezed + json_serializable), remote/local data sources, repository
    presentation/  NoticesController, NoticesViewController, screen, widgets
```

Stack: `flutter_riverpod` + `riverpod_annotation` (codegen), `go_router`, `dio`, `freezed`,
`easy_localization`, `shared_preferences`, `connectivity_plus`.

## Key decisions

1. **The mock API is a Dio interceptor.** `MockNoticeInterceptor` answers the brief's endpoints
   from `assets/mock/notices.json` after the delay, so no request leaves the phone. The data
   source, repository and controller are the same code they would be for a real server: remove
   the interceptor, set a base URL, and nothing else changes.
2. **Read flags are kept in two places, as the brief asks.** The mock server keeps them in
   memory, so the next `GET` returns the new state. The phone saves them in `shared_preferences`
   after the server says yes, so they survive a restart. The rule is
   `read = (server ∨ saved read) ∧ ¬saved unread`.
3. **Optimistic updates in two layers.** `NoticesState` holds the list the server confirmed, plus
   a `pending` map of changes still on their way (id → read or unread) and a `savingAll` flag.
   The screen shows the sum of the two, so the badge counts down the moment a card opens. When a
   save fails, it drops only its own entry. That undoes exactly that change: a read confirmed
   meanwhile stays read, and an Undo sent later is not lost.
4. **The double-tap guard is the state itself.** The first tap puts the id in `pending`, so the
   second tap finds it "already read" and sends nothing. *Mark all read* is disabled while it runs.
5. **Errors never reach the screen raw.** The repository turns every Dio or parsing error into a
   `Failure` (`network`, `server` or `unknown`), and the screen shows translated text only.
   Riverpod 3's automatic retry is switched off for the list, so a failed load stays on the error
   view until the user taps Retry.
6. **Offline is real.** Before answering, the interceptor asks `connectivity_plus`. With no
   connection it throws a connection error, just like a real request would.
7. **Unread is obvious without colour.** Unread cards have a bold title, a "● New" label and an
   accent bar. Read cards have a regular-weight, muted title. They are faded with colour, not
   opacity, because opacity would drop the text below 4.5 : 1 contrast.
8. **The card opens in place.** It expands with `AnimatedSize`, one card at a time, and there is
   no detail route. On the Unread chip, a card you just opened stays in the list until you change
   the chip or refresh, so it doesn't vanish from under your finger.
9. **Screens never import the data layer, and a test checks it.** `noticeRepositoryProvider` is
   declared in the domain, and `lib/app/app_overrides.dart` points it at the data layer's class.
   `test/architecture_test.dart` fails if `presentation/` imports `data/`, or if `domain/` imports
   Dio or storage.
10. **Times use the server's clock.** The brief's `published_at` is only a time of day
    (`"09:45:00"`). The mock turns it into a full date: today, or the day before if that time is
    still ahead, and `days_ago` for our own seven notices. "2 h ago" is measured against
    `server_time`, and days are counted on the phone's calendar.
11. **Both languages are complete.** Every string comes from `en.json` / `bn.json` through
    `context.tr`, so a language switch rebuilds at once. Counts and times use Bangla digits in
    Bangla. A test fails if a widget in `lib/` shows a string literal.
12. **Accessibility is tested.** Each card reads as one sentence ("Unread. Exam reminder. 2 h
    ago, Exams"), with its expanded state and custom actions for swipe and copy. Widget tests run
    Flutter's tap-target, label and text-contrast guidelines in light and dark, and check 200 %
    text on a 360 dp phone in both languages. App-bar text is capped at 1.2× so it still fits;
    the list scales fully.

### Bonus

- **Category chips:** Exams · Classes · General.
- **Swipe to mark read or unread, with Undo.** The card springs back, and screen readers get the
  same action in their menu. The brief's API has no way back to unread, so we added
  `POST /notices/{id}/unread` to the mock and an `unread_ids` list on the phone.
- **Attachment chip.** A paperclip on cards with a link, and a chip with the file name when the
  card is open. The links are made up (`example.com`), so the chip copies the link instead of
  opening it.

## What I cut

- **Opening attachments.** The chip copies the link. Opening it would add `url_launcher` and
  platform setup for links that don't exist.
- **An offline copy of the list.** If the first load fails, the error view shows. Read flags are
  kept on the phone, but the notices themselves are not.
- **A shimmer on the skeleton.** It is static grey shapes in the cards' layout.
- **Golden tests.** Widget tests cover the behaviour, but nothing compares pixels. The only
  on-device runs are the two that make the screenshots and the recording (below); they drive
  the app but are not a test suite.

## What I would do with more time

- Cache the last list (and show it with an "offline" banner) instead of a bare error.
- Golden tests for light/dark × en/bn, and the on-device runs turned into real flow tests in CI.
- CI (GitHub Actions) that runs analyze, format and test on every push.
- Open attachments with `url_launcher`, and add a shimmer to the skeleton.
- Pagination and a real backend behind the same `NoticeRepository`.

## Screenshots

All taken on one phone (iPhone 16 simulator) by the app itself, not mocked up. Files are in
[`docs/screenshots/`](docs/screenshots/). To make them again, on a booted simulator:

```bash
xcrun simctl list devices booted     # the simulator's id
fvm flutter drive --driver=test_driver/integration_test.dart \
  --target=integration_test/screenshots_test.dart -d SIMULATOR_ID
tool/record_demo.sh SIMULATOR_ID     # the 30 s recording
```

`integration_test/screenshots_test.dart` walks through every state with the real mock API and
debug switches and saves a screenshot at each one; `tool/record_demo.sh` runs
`integration_test/demo_test.dart` at a human pace and records the simulator's screen.

| Notices | Opened | Save failed (rollback) |
|---|---|---|
| ![Notices](docs/screenshots/01-notices.png) | ![Opened](docs/screenshots/02-opened.png) | ![Save failed](docs/screenshots/03-save-failed.png) |

| Loading | Empty | Unread: all caught up |
|---|---|---|
| ![Loading](docs/screenshots/04-loading.png) | ![Empty](docs/screenshots/05-empty.png) | ![All caught up](docs/screenshots/06-caught-up.png) |

| Error | Dark | Bangla |
|---|---|---|
| ![Error](docs/screenshots/07-error.png) | ![Dark](docs/screenshots/08-dark.png) | ![Bangla](docs/screenshots/09-bangla.png) |

| Swipe + Undo (bonus) | Attachment (bonus) | Debug switches |
|---|---|---|
| ![Swipe](docs/screenshots/10-swipe-undo.png) | ![Attachment](docs/screenshots/11-attachment.png) | ![Debug](docs/screenshots/12-debug.png) |

Screen recording (29 s: loading → open → failed save and Retry → swipe and Undo → Mark all read
→ Bangla → dark): [docs/screenshots/recording.mp4](docs/screenshots/recording.mp4)

## Commits

The history follows the plan, with one commit per step: setup, theme and localization, domain,
data, controller, screen, polish, and then the three bonus features.

## AI usage

I built this with Claude Code (Claude Opus 5.5). [docs/AI_PROMPTS.md](docs/AI_PROMPTS.md) has
how I worked with it, where it got things wrong and how that was caught, what I would do
differently, and then the prompts one by one with what came out of each (two left out, as
noted there).

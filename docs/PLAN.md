# Notice 101 — Plan

Step-by-step build plan for the brief in [`BRIEF.md`](BRIEF.md). Each step ends with
`flutter analyze` clean, `dart format` applied and **one commit**, so the history tells the story
(the brief asks for at least 3 meaningful commits; this plan gives about 9).
Rule: finish the core well before touching a bonus.

Status: ☐ not started · ◐ in progress · ☑ done

---

## 0. Open points (answer before Step 1)

| # | Question | Proposal |
|---|---|---|
| Q1 | The project was created with Flutter **3.38.4**; latest stable is **3.50.2** (Dec 4, 2026). The brief says "latest stable". | Pin **3.50.2** with FVM (`.fvmrc`) and re-run `flutter create .` on it. |
| Q2 | The brief says both "5 s delay" (Must have, States) and "about half a second" (Mock API). | Default **5 s** (what reviewers will check), a debug switch to drop it to 0.5 s. |
| Q3 | `published_at` is only a time (`"09:45:00"`), but the wireframes show "2 h ago", "Yesterday", "Mon". | Keep the brief's 5 notices as given; the mock fills `published_at` as a full ISO date-time (today at that time, and earlier days for our 7) and sends `server_time`, so "2 h ago" is computed against the server's clock. |
| Q4 | Bangla text needs a font that renders conjuncts well. | Use the phone's system font (Android/iOS both ship Bangla). No bundled font. |

---

## 1. Architecture (decided)

```
lib/
  main.dart                     bootstrap: easy_localization, shared_preferences, ProviderScope
  app/                          app.dart (MaterialApp.router), router.dart (go_router, one route "/")
  core/
    theme/                      AppColors (ThemeExtension), AppSpacing, AppTheme light + dark
    network/                    dio provider (error → Failure mapping is in NoticeRepositoryImpl)
    network/mock/               MockNoticeInterceptor (answers the 4 endpoints), MockServer (in-memory flags)
    storage/                    sharedPreferencesProvider (opened in main, passed in by override)
    debug/                      DebugSwitches (fail next load / fail next save / empty / delay) + debug sheet
    widgets/                    Skeleton, EmptyView, ErrorView, shared bits
    utils/                      relative time ("2 h ago", "Yesterday", weekday) in en + bn digits
  features/notices/
    data/
      datasources/              NoticeRemoteDataSource (dio), NoticeLocalDataSource (read ids in shared_preferences)
      dtos/                     NoticeDto, NoticeListResponse (freezed + json_serializable)
      repositories/             NoticeRepositoryImpl (+ its riverpod provider)
    domain/
      entities/                 Notice, NoticeCategory (freezed, no JSON)
      repositories/             NoticeRepository (abstract) + its provider; failures/: Failure enum
    presentation/
      controllers/              NoticesController (@riverpod AsyncNotifier), filter + expanded providers
      screens/                  NoticesScreen
      widgets/                  NoticeCard, FilterChips, UnreadBadge, NoticeSkeleton, …
assets/
  mock/notices.json             12 notices (en + bn)
  translations/en.json, bn.json
test/features/notices/          controller + repository + widget tests
docs/                           BRIEF.md, PLAN.md, AI_PROMPTS.md, screenshots/
```

**Layer rule:** `presentation` imports only `domain` (and `core`). The repository *provider* that
binds `NoticeRepository` → `NoticeRepositoryImpl` lives in `data/`, and the controller reads it
through the abstract type via a provider declared in `domain/` and overridden in `main.dart`
(`ProviderScope(overrides: appOverrides(prefs))`, `lib/app/app_overrides.dart`), so no screen or controller file imports `data/`.
A test (`test/architecture_test.dart`) greps `presentation/` for `/data/` imports and fails if any appear.

**Packages** (latest versions checked at Step 1):
`flutter_riverpod`, `riverpod_annotation`, `go_router`, `dio`, `freezed_annotation`,
`json_annotation`, `easy_localization`, `shared_preferences`, `connectivity_plus`, `skeletonizer`
(or a hand-made shimmer); dev: `build_runner`, `riverpod_generator`, `freezed`,
`json_serializable`, `flutter_lints`, `mocktail`.

## 2. Key design decisions

1. **Mock API = Dio interceptor.** `MockNoticeInterceptor` answers `GET /notices`,
   `GET /notices?filter=unread`, `POST /notices/{id}/read`, `POST /notices/read-all` from
   `assets/mock/notices.json`, after the configured delay. The code above the interceptor is the
   same as for a real server (swap the interceptor for a base URL and nothing else changes).
2. **Read flags in two places, as the brief says.** The mock server keeps them in memory (the next
   GET returns the new state). The repository writes the read ids to `shared_preferences` after a
   successful save and merges them into every fetch (`read = server || local`), so a restart —
   which resets the mock's memory — still shows them read.
3. **Offline = real error.** Before answering, the interceptor checks `connectivity_plus`; with no
   connection it throws `DioExceptionType.connectionError`. So "turn off the internet" shows the
   error state for real, and Retry works once it's back.
4. **Debug switches, no random errors.** `DebugSwitches` (debug builds only, opened from a small
   bug icon / long-press on the title): *Fail next load*, *Fail next save*, *Empty response*,
   *Delay 5 s / 0.5 s*. Each "fail" flag is one-shot — it resets after it fires. The empty state is
   also reachable the way the brief says: a commented line in `MockNoticeInterceptor`.
5. **Optimistic updates with rollback.** `NoticesController` updates state first, then calls the
   repository. On failure it puts back exactly the previous `isRead` for the affected ids (not the
   whole list, so other changes made meanwhile survive) and the screen shows a snackbar
   "Couldn't mark as read · Retry". Retry re-runs the same action. Errors are mapped to a
   `Failure` enum → translated text; no raw exception text reaches the UI.
6. **Double-tap guard.** The controller keeps `pendingIds`; a mark-read for an id already pending
   is ignored, and Mark all read is disabled while it runs. Expand/collapse stays instant.
7. **Unread without colour alone.** Unread card: bold title, a "New" text label, a filled dot and a
   left accent bar, full opacity. Read card: regular weight, faded (≈ 55 % opacity), no label.
   Each card has a `Semantics` label ("Unread. Exam reminder. 2 h ago, Exams").
8. **In-place expand.** `AnimatedSize` inside the card; one card open at a time; opening marks it
   read. The Unread filter keeps a just-read card visible until the filter is changed or the list
   is refreshed, so the card doesn't vanish from under the finger.
9. **Unread badge** next to the "Unread" chip (and the title), from a derived provider, so it counts
   down the moment a card is opened and goes back up on rollback.
10. **Localization.** `easy_localization`, `en.json` / `bn.json`, a language toggle in the app bar.
    Notice title/body pick `title_en`/`title_bn` by locale; relative time and counts use Bangla
    digits in `bn`.
11. **Theme.** `AppColors` `ThemeExtension` built from the palette (`#0891B2` primary, `#E6F6FA`
    tint, `#0F2530` ink, `#E5484D` error) with a dark variant; `AppSpacing` constants. Follows the
    system theme, with a toggle. Check text/background contrast ≥ 4.5 : 1 in both modes.

---

## 3. Steps

### ☑ Step 1 — Project setup
- Settle Q1–Q4. Pin Flutter with FVM, `git init`, sensible `.gitignore` (keep `.idea` out).
- Add packages; `analysis_options.yaml` (flutter_lints + `riverpod_lint`/`custom_lint` if it fits).
- Folder structure (already laid out), `build_runner` runs clean, app boots to an empty screen.
- **Commit:** `chore: set up Flutter project, packages and feature-first structure`

### ☑ Step 2 — Theme, localization and app shell
- `AppColors`, `AppSpacing`, `AppTheme` (light + dark).
- `easy_localization` with `en.json` / `bn.json` (every string the screens need), language + theme toggles.
- `go_router` with the single `/` route, `MaterialApp.router`.
- **Commit:** `feat: theme (light/dark), en/bn localization and router shell`

### ☑ Step 3 — Domain layer
- `Notice` entity (freezed), `NoticeCategory` enum, `NoticeRepository` interface,
  `Failure` type (`network`, `server`, `unknown`).
- **Commit:** `feat(notices): domain entities and repository contract`

### ☑ Step 4 — Mock API + data layer
- `assets/mock/notices.json` — the brief's 5 + 7 more (en + bn, all three categories, mixed read
  flags, 1–2 with a `link` for the bonus).
- `MockServer` (in-memory flags) + `MockNoticeInterceptor` (4 endpoints, delay, offline check,
  debug switches) + `DebugSwitches`.
- DTOs (freezed + json_serializable), remote + local data sources, `NoticeRepositoryImpl`
  (merge local read ids, save after success, map errors to `Failure`).
- Unit tests: repository merge, read-all count, one-shot failures.
- **Commit:** `feat(notices): mock API via Dio interceptor, DTOs and repository with local read state`

### ☑ Step 5 — Controller (state + optimistic logic)
- `NoticesController` (`@riverpod` AsyncNotifier): load, refresh, `markRead(id)`, `markAllRead()`,
  rollback, pending guard; providers for filter, expanded id, unread count, visible list.
- Unit tests: optimistic → success, optimistic → failure rolls back, double tap sends one call,
  mark-all rollback.
- *As built:* `NoticesState` keeps the server-confirmed list plus an optimistic layer
  (`savingIds`, `savingAll`); a failed save just drops its own entry, so a rollback never undoes
  another change. Save methods return `Failure?` for the snackbar. `retry: _noRetry` (Riverpod 3
  would auto-retry a failed load). `NoticesViewController` holds filter, expanded id and the
  "kept" ids of the Unread chip; `unreadCountProvider`, `visibleNoticesProvider` derive from both.
  A failed pull-to-refresh keeps the list and returns the failure (Step 6: snackbar).
- **Commit:** `feat(notices): controller with optimistic mark-read, rollback and double-tap guard`

### ☑ Step 6 — Notices screen and the three states
- Header (title, unread badge, Mark all read), chips (All · Unread [n]), list of `NoticeCard`s
  with in-place expand, pull to refresh.
- Loading skeleton (stays the full 5 s), Empty view ("No notices yet"), Unread empty
  ("You're all caught up"), Error view with Retry, snackbar with Retry on a failed save.
- Debug sheet for the switches.
- Widget tests: each state, tap → expands + badge counts down, failed save → unread again + snackbar.
- *As built:* read cards are "faded" with a regular-weight `inkMuted` title and a grey icon tile
  instead of 55 % opacity (opacity would drop the text under 4.5 : 1). The unread badge sits on
  the Unread chip. The debug sheet opens from a long-press on the title (debug builds only), so
  the app bar fits a 360 dp phone. Failed pull-to-refresh keeps the list and shows a snackbar.
  Widget tests use `FakeNoticeRepository` through `pumpApp(repository: …)`, not the mock API
  (5 s real timers, connectivity plugin).
- **Commit:** `feat(notices): notices screen with in-place expand, states and rollback snackbar`

### ☑ Step 7 — Polish and accessibility
- Semantics labels, tap targets ≥ 48 dp, text scaling, contrast check in both themes,
  Bangla layout check, no hard-coded strings (grep), `flutter analyze` + `dart format`.
- *As built:* each card is one semantics node ("Unread. Title. 2 h ago, Exams", + body when
  open, `expanded` state, tap action); the badge reads "2 unread". Tests run Flutter's tap-target,
  label and text-contrast guidelines in light and dark, 200 % text on 360 dp in en + bn, a
  3 : 1 check for icons and unread marks, and a grep for string literals in widgets. App-bar text
  is clamped to 1.2× (title + Mark all read) so it fits at 200 %; the list scales fully.
- **Commit:** `polish: accessibility, contrast and Bangla layout`

### ☑ Step 8 — Bonus (only if the core is solid)
- ☑ Category chips (Exams · Classes · General): `NoticeFilter` enum carries its category; chips row scrolls sideways.
- ☑ Swipe to mark read / unread with an Undo snackbar: `Dismissible` + `confirmDismiss → false`
  (card springs back), a custom semantics action for screen readers. Needs a way back to unread
  the brief's API lacks: our `POST /notices/{id}/unread`, plus `notices.unread_ids` on the phone
  (read = (server ∨ phone-read) ∧ ¬phone-unread). `NoticesState.pending` maps id → target, and a
  finished save drops its entry only if no newer change (Undo) replaced it.
- ☑ Attachment chip when a notice has a `link`: a paperclip in the meta line, and an
  `ActionChip` with the file name in the opened card. The links are made up (example.com), so
  the chip copies the link ("Link copied") instead of adding `url_launcher`; screen readers hear
  "Attachment: …" and get a "Copy link" action.
- **Commit(s):** `feat(notices): category filter`, `feat(notices): swipe to toggle read with undo`, …

### ☑ Step 9 — Deliverables
- README: how to run, key decisions, what was cut, what I'd do with more time, link to the AI log.
- `docs/AI_PROMPTS.md` complete.
- Screenshots of every screen on one phone (`docs/screenshots/`): Notices, Opened, Save failed,
  Loading, Empty, Unread empty, Error — light + dark, en + bn where it matters — and a 30 s recording.
- Final `flutter analyze`, `dart format --set-exit-if-changed .`, `flutter test`.
- *As built:* README written (run, every state, decisions, bonus, cuts, more time, screenshot
  grid `01-notices.png` … `12-debug.png` + `recording.mp4`). Writing "how to see every state"
  showed the error view was unreachable with the debug switch (pull to refresh keeps the list,
  restart resets the switches), so the debug sheet got *Reload from scratch*, and the screen's
  state switch now checks loading → error → data (Riverpod keeps the last list in those states).
  Screenshots and the recording are real, made on the iPhone 16 simulator by
  `integration_test/screenshots_test.dart` (via `test_driver/integration_test.dart`) and
  `tool/record_demo.sh` + `integration_test/demo_test.dart`. Building for iOS showed
  `connectivity_plus` 7.3 needs Xcode 26, so it is held at `>=7.0.0 <7.1.0`. The recording also
  showed the Undo snackbar never went away (an action makes a SnackBar persist since 3.29), so
  it has `persist: false`; the "Couldn't … · RETRY" ones still stay.
- **Commit:** `docs: README, AI usage log and screenshots`

---

## 4. Definition of done (checklist from the brief)

- [ ] Repository + mock API (local JSON, 5 s delay), Dio interceptor
- [ ] All / Unread chips, unread badge, pull to refresh
- [ ] Optimistic mark-read on open + Mark all read, both roll back; double taps guarded
- [ ] In-place expand, no detail screen
- [ ] Read state survives restart
- [ ] Loading (skeleton 5 s) · Empty · Error with Retry (internet off) — verified
- [ ] "You're all caught up" on Unread
- [ ] Unread obvious without colour alone
- [ ] Rollback snackbar with Retry, no raw error
- [ ] 12 notices en + bn; one-shot debug switch for load / save failure
- [ ] Riverpod codegen, go_router, dio, freezed; feature folders; screens don't import data
- [ ] easy_localization, no hard-coded text; theme colours/spacing; light + dark
- [ ] ≥ 3 meaningful commits; analyze clean; formatted
- [ ] README (run, decisions, cuts, more time) + AI prompt log
- [ ] Screenshots of every screen + 30 s recording

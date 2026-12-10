# CLAUDE.md

Notice 101: a Flutter take-home for 10 Minute School. The brief is `docs/BRIEF.md` (written out from
`docs/Assessment Brief.pdf`, which wins if they differ); the step-by-step plan and decisions are `docs/PLAN.md`.

## Where we are (2026-12-10)

- Done: Step 1 — Flutter **3.50.2 pinned with FVM** (`.fvmrc`; run `fvm flutter …`), packages added,
  lints incl. `riverpod_lint` (analysis_options `plugins:`), app boots to an empty screen.
  3.50.2 deprecates `package:flutter/material.dart`: import `package:material_ui/material_ui.dart`.
- Git: `eddda91` (scaffold + docs), `2b48208` (Step 1), `66c6e0a` (Step 2) pushed to `origin/main`, author `jubayed004`.
- Done: Step 2 — `AppColors`/`AppSpacing`/`AppTheme` (light + dark, contrast test), en/bn JSON,
  language + theme toggles, `go_router` shell.
- Done: Step 3 (`dadd822`) — `Notice`, `LocalizedText` (en+bn, `of(code)`),
  `NoticeCategory`, `NoticeFeed` (server_time + list), `Failure` enum (implements Exception,
  repository throws only it), `NoticeRepository` (getNotices / markAsRead / markAllAsRead).
- Done: Step 4 (`4d29d1a`) — `assets/mock/notices.json` (12; `published_at` time
  + `days_ago`, MockServer makes full UTC dates), `DebugSwitches` (ChangeNotifier, one-shot fails,
  delay 5 s / 0.5 s, empty), `MockNoticeInterceptor`, `dioProvider`, DTOs, data sources,
  `NoticeRepositoryImpl` (read = server || phone; saves after success; `_guard` → `Failure`).
  `noticeRepositoryProvider` lives in domain, bound in `lib/app/app_overrides.dart`.
  Riverpod 3: `Override` comes from `package:flutter_riverpod/misc.dart`.
- Done: Step 5 (`2b5b8bd`) — `NoticesController` (confirmed list + optimistic
  `savingIds`/`savingAll`, methods return `Failure?`, `retry: _noRetry`), `NoticesViewController`
  (filter, expandedId, keptIds), `unreadCountProvider`, `visibleNoticesProvider`.
- Done: Step 6 (`23f99c5`) — `NoticesScreen` (switch on AsyncValue: data /
  error / skeleton), `NoticeCard` (Stack accent bar, `AnimatedSize`), `NoticeFilterChips` (badge),
  `NoticeListSkeleton`, `core/widgets/status_view.dart`, `core/utils/relative_time.dart` +
  `localized_number.dart`, `core/debug/debug_sheet.dart` (long-press title), `_runSave` snackbar.
  Fake repo lives in `test/helpers/`.
- Done: Step 7 (`9f065e9`) — card `Semantics` (one sentence,
  `notices.cardSemantics` with namedArgs), badge `semanticsLabel`, title 48 dp long-press target,
  app-bar text clamped to 1.2×, `accessibility_test.dart`, `no_hardcoded_text_test.dart`,
  non-text contrast test. In tests use `isSemantics` (`containsSemantics` is deprecated).
- Step 8 (bonus): ☑ category filter (`6b70be1`), ☑ swipe read/unread + Undo (`6d10f70`; adds
  `POST /notices/{id}/unread`, `markAsUnread`, `unread_ids`, `NoticesState.pending` map),
  ☑ attachment chip (`6d93d95`; copies the link, no url_launcher).
- Step 9 done (`ed57867` README; then real screenshots + recording): made on the iPhone 16
  simulator by `integration_test/screenshots_test.dart` (`flutter drive`, writes
  `docs/screenshots/*.png`) and `tool/record_demo.sh` (`demo_test.dart`, 29 s mp4).
  `connectivity_plus` held `<7.1` (7.1+ needs Xcode 26). Undo snackbar has `persist: false`.
  On iOS `flutter drive` does not show the app's prints; a second simulated long-press on the
  title doesn't open the sheet, so later sheets are opened by calling `showDebugSheet`.
- The user sometimes says not to log a given prompt in `AI_PROMPTS.md`; respect that per prompt.
- From 2026-12-10 (after prompt #38) the user said: log no further prompts in `AI_PROMPTS.md`.
- `PLAN.md` § 0 Q1–Q4: all accepted as proposed (2026-12-09).
- The user writes in Bangla (Latin letters); answer in the same way. Docs and code stay in English.

## Working rules

- After building a step, walk the user through the code itself: each file, key lines, why (interview prep).
- Work one Plan step at a time, only when the user says to start it. Mark the step ◐ / ☑ in `PLAN.md`.
- Each step ends with `flutter analyze` clean, `dart format .`, tests green and one commit
  (message as listed in the plan).
- **The user runs all git themselves** (init, commit, push, creating the GitHub repo). Never run
  them; at the end of a step, give the exact commands and the commit message to copy.
  GitHub repo: https://github.com/jubayed004/optimistic-notice-board (public, created 2026-12-09).
- Append every user prompt, word for word, to `docs/AI_PROMPTS.md` (the brief requires the log).
- Core before bonus. Don't add features the brief doesn't ask for.

## Rules from the brief

- Stack: `flutter_riverpod` + `riverpod_annotation` codegen, `go_router`, `dio`, `freezed`.
- `features/<name>/{data,domain,presentation}`; **presentation never imports data**.
- All user text through `easy_localization` (`assets/translations/en.json`, `bn.json`). In widgets use
  `context.tr('key')`, never `'key'.tr()`: only the context form rebuilds the widget when the language changes.
- Colours and spacing only from the theme (`core/theme`); light and dark.
- Mock data only (Dio interceptor over `assets/mock/notices.json`); no random errors, only the
  one-shot debug switches.

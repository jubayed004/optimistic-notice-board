# CLAUDE.md

Notice 101: a Flutter take-home for 10 Minute School. The brief is `docs/BRIEF.md` (written out from
`docs/Assessment Brief.pdf`, which wins if they differ); the step-by-step plan and decisions are `docs/PLAN.md`.

## Where we are (2026-12-09)

- Done: Step 1 — Flutter **3.50.2 pinned with FVM** (`.fvmrc`; run `fvm flutter …`), packages added,
  lints incl. `riverpod_lint` (analysis_options `plugins:`), app boots to an empty screen.
  3.50.2 deprecates `package:flutter/material.dart`: import `package:material_ui/material_ui.dart`.
- Git: `eddda91` (scaffold + docs), `2b48208` (Step 1) pushed to `origin/main`, author `jubayed004`.
- Done: Step 2 — `AppColors`/`AppSpacing`/`AppTheme` (light + dark, contrast test), en/bn JSON,
  language + theme toggles, `go_router` shell. Not committed yet when written.
- Next: Step 3 (domain layer) — only when the user says.
- `PLAN.md` § 0 Q1–Q4: all accepted as proposed (2026-12-09).
- The user writes in Bangla (Latin letters); answer in the same way. Docs and code stay in English.

## Working rules

- Before each step, explain it simply first (the user must defend the code in the interview).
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

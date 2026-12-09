# CLAUDE.md

Notice 101: a Flutter take-home for 10 Minute School. The brief is `docs/BRIEF.md` (written out from
`docs/Assessment Brief.pdf`, which wins if they differ); the step-by-step plan and decisions are `docs/PLAN.md`.

## Where we are (2026-12-09)

- Done: `flutter create` (3.38.4), folder structure (`.gitkeep` placeholders), BRIEF / PLAN / AI_PROMPTS / README outline.
- Not done: no git repo yet, no packages, no code. Plan Step 1 is next — only when the user says.
- Waiting on the user: the four open points in `PLAN.md` § 0 (Flutter 3.50.2 via FVM, 5 s default delay,
  full date-time in `published_at`, system font for Bangla). Ask about them before Step 1 if still unanswered.
- The user writes in Bangla (Latin letters); answer in the same way. Docs and code stay in English.

## Working rules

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
- All user text through `easy_localization` (`assets/translations/en.json`, `bn.json`).
- Colours and spacing only from the theme (`core/theme`); light and dark.
- Mock data only (Dio interceptor over `assets/mock/notices.json`); no random errors, only the
  one-shot debug switches.

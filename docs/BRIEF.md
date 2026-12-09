# Notice 101 — Assessment brief (10 Minute School)

A copy of `Assessment Brief.pdf`, written out so it can be read and checked off in the repo.
The PDF is the source; if the two ever differ, the PDF wins.

## Goal

A small notice board on a single screen. Students see notices, unread ones stand out, and tapping
a notice opens it in place and marks it read straight away. A failed save must roll back kindly.

## Design direction

- **Mood:** calm, clear and scannable. Unread items are obvious at a glance; read items fade back.
- **Suggested palette:** `#0891B2` (primary) · `#E6F6FA` (soft tint) · `#0F2530` (ink) · `#E5484D` (error)

## Screens (wireframes)

1. **Notices** — title "Notices", "Mark all read" top right; chips All · Unread · Exams · Classes;
   cards with an icon tile, bold title, "2 h ago · Exams" meta, a "New" label on unread cards;
   read cards (Holiday notice, Fee reminder) faded.
2. **Notice opened (in place)** — the tapped card expands under itself to show the full text.
3. **Save failed (rollback)** — the item is unread again; a dark snackbar
   "Couldn't mark as read" with **RETRY**.

## States (every list or fetch screen)

1. **Loading** — skeleton placeholders (a square tile and two lines per row). Mock API keeps a
   5-second delay; the skeleton must stay visible for those 5 s.
2. **Empty** — commenting out the mock response triggers it. Megaphone in a soft circle,
   "No notices yet", "New notices from your school show up here".
3. **Error** — warning icon in a soft red circle, "Couldn't load notices",
   "Check your connection and try again.", **Retry**. Shown with the internet off; Retry works
   after reconnecting.

Expected: all three states implemented and visually verified.

## UI/UX requirements

- Unread is obvious **without colour alone**.
- Tapping a notice expands it in place and marks it read instantly; the unread badge counts down at once.
- A failed save rolls back kindly: the item becomes unread again and a snackbar offers Retry. No raw error.
- Pull to refresh and skeletons. The Unread filter shows a friendly empty view ("You're all caught up").

## Must have

- Fetch notices through a **repository** from a **mock API** (the local JSON file, answered after a
  5 s delay). A Dio mock adapter is a good way; a plain fake class is fine too.
- List with **All / Unread** filter chips and an **unread count badge**. **Pull to refresh**.
- **Optimistic** mark-as-read (on open) and **Mark all read**, both with **rollback** if the mock save
  fails. **Protect against double taps.**
- Tapping a notice expands it in place to show the full text. **No separate detail screen.**
- Read state **survives an app restart** (local storage).

## Bonus (optional)

- Category filter chips.
- Swipe to mark read or unread, with undo.
- An attachment chip when a notice has a link.

## Data

Mock JSON with **12 notices** in English and Bangla (category, time, read flag). No random errors:
a small **debug switch** makes the **next load or save fail once**, to show the error state and the rollback.

## Stack and rules

- Latest stable Flutter, Dart 3.
- `flutter_riverpod` with `riverpod_annotation` codegen, `go_router`, `dio`, `freezed`.
- Folders per feature: `features/<name>/{data,domain,presentation}`. **Screens never import the data layer.**
- Bangla and English with `easy_localization`. No hard-coded user text.
- Colours and spacing from the theme. Light and dark mode.
- Mock data only. No real API keys.

## Deliverables

- Git repo with **at least 3 meaningful commits**.
- `flutter analyze` clean, code formatted.
- README: how to run, key decisions, what was cut, what I'd do with more time.
- AI usage log in the README: all prompts, in a file, one by one.
- Screenshots of every screen on one phone, plus a 30-second screen recording.

## Mock API

| Call | Returns | Notes |
|---|---|---|
| `GET /notices` | `200` `{ server_time, notices: [...] }` | All notices |
| `GET /notices?filter=unread` | `200`, same shape | Only `is_read: false` |
| `POST /notices/{id}/read` | `200` `{ id, is_read: true }` | Marks one read |
| `POST /notices/read-all` | `200` `{ updated: <count> }` | Marks all read |

### Keep the read state

- Read flags live in memory inside the mock API; after a successful read the next `GET` returns the new state.
- Read flags are also saved in local storage, so they survive an app restart.
- All data is fictional.

### Sample data (5 of the 12; the other 7 are ours to write)

```json
{
  "notices": [
    { "id": "n_001", "category": "classes",
      "title_en": "Class rescheduled", "title_bn": "ক্লাসের সময় পরিবর্তন",
      "body_en": "Tomorrow's Math class moves from 4 PM to 5 PM.",
      "body_bn": "আগামীকালের গণিত ক্লাস বিকাল ৪টার বদলে ৫টায় হবে।",
      "published_at": "09:45:00", "is_read": false },
    { "id": "n_002", "category": "general",
      "title_en": "Holiday notice", "title_bn": "ছুটির বিজ্ঞপ্তি",
      "body_en": "Classes will be off on Monday for the national holiday.",
      "body_bn": "জাতীয় ছুটির কারণে সোমবার ক্লাস বন্ধ থাকবে।",
      "published_at": "11:59:59", "is_read": true },
    { "id": "n_003", "category": "exams",
      "title_en": "Exam reminder", "title_bn": "পরীক্ষার অনুস্মারক",
      "body_en": "Model Test 2 starts tomorrow at 10 AM. Be ready 10 minutes early.",
      "body_bn": "মডেল টেস্ট ২ আগামীকাল সকাল ১০টায় শুরু হবে। ১০ মিনিট আগে প্রস্তুত থাকুন।",
      "published_at": "16:00:01", "is_read": false },
    { "id": "n_004", "category": "general",
      "title_en": "App update available", "title_bn": "অ্যাপের নতুন সংস্করণ এসেছে",
      "body_en": "Update the app to get the latest fixes and features.",
      "body_bn": "সর্বশেষ ফিক্স ও ফিচার পেতে অ্যাপ আপডেট করুন।",
      "published_at": "17:30:00", "is_read": true },
    { "id": "n_005", "category": "classes",
      "title_en": "Live class recording available", "title_bn": "লাইভ ক্লাসের রেকর্ডিং পাওয়া যাচ্ছে",
      "body_en": "Yesterday's English class recording is now available.",
      "body_bn": "গতকালের ইংরেজি ক্লাসের রেকর্ডিং এখন পাওয়া যাচ্ছে।",
      "published_at": "19:00:00", "is_read": true }
  ]
}
```

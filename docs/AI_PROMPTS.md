# AI usage log

Every prompt given to an AI tool while building Notice 101, in order, word for word,
with a one-line note on what came out of it and what I checked or changed by hand.

Tool: Claude Code (model: Claude Opus 5.5).

---

### 1 — 2026-12-09 · Plan and project structure

> '/Users/zicore/zicore-attendance-app/Assessment Brief.pdf' eita amake diche ek compny thake name
> tar 10 minintue school akhon amake ekta priject folder tar por stugture kore dau ei khne je vabe
> bolche tar .md file banabe tar por ami bole kaj start korbe age plan koro tar por kaj start koro
> setp by setp are unerstand?

(Bangla, in Latin letters: "A company, 10 Minute School, gave me this. Make me a project folder,
then the structure as it says, make the .md files, and start the work when I say. Plan first, then
work step by step.")

**Result:** folder structure under `lib/`, `assets/`, `docs/`, `test/`; `docs/BRIEF.md`,
`docs/PLAN.md`, this log, a README outline and `CLAUDE.md`. No code yet.

---

### 2 — 2026-12-09 · Hand over to the project's own session

> sono aita alada project so alada kore korba age project create koro tar por amr oi project jaia
> tumke baki kaj korte bolbo apadoro tumi save kore rakho akhon ja korte bolcho oita oi project e
> jaia korbo bojhte parcho?

("This is a separate project, so keep it separate: create the project first, then I'll go into it
and ask you for the rest. For now save everything; what you proposed we'll do inside that project.")

**Result:** the brief PDF copied into `docs/`; `CLAUDE.md` now says where the work stands and what
is next, so a new session in this folder starts from there.

---

### 3 — 2026-12-09 · GitHub repository name

> amr github e repository ki name deua jai

("What name can I give my GitHub repository?")

**Result:** suggested `notice-101` (matches the project folder and app name); no repo created.

---

### 4 — 2026-12-09 · A more meaningful repository name

> notice-101 nam ta kmn dekhai meaning full name dau app er conner case cinta kore

("notice-101 looks odd; give a meaningful name, thinking about the app's corner cases.")

**Result:** suggested names built on what the app does (optimistic read state with rollback,
offline-safe, bilingual); recommended `notice-board-optimistic`. No repo created.

---

### 5 — 2026-12-09 · Create the repository

> optimistic-notice-board nam ta thik ache, repo create koro

("The name optimistic-notice-board is fine, create the repo.")

**Result:** the GitHub CLI (`gh`) isn't installed on this machine, so the repo couldn't be created
yet; asked whether to install it or create the repo on github.com, and whether it should be public.

---

### 6 — 2026-12-09 · I do git myself

> ami manunaly commit korbo push korbo tumi just amake guide korba tumi korba nah

("I'll commit and push by hand; you only guide me, don't do it yourself.")

**Result:** Claude no longer runs git commit/push or creates the GitHub repo; it gives the commands
for me to run. Noted in `CLAUDE.md`.

---

### 7 — 2026-12-09 · Where is the login code?

> (pasted the GitHub "Authorize your device" page: "Enter the code displayed in the app or on the
> device you're signing in to.")
> eita koi pabo code

("Where do I get this code?")

**Result:** explained that `gh auth login` prints the code in the terminal, and that the command
must still be running while the code is entered.

---

### 8 — 2026-12-09 · Where is the login code? (again)

> (pasted the GitHub "Authorize your device" page again)
> ei khne je code ta dite hobe kkoi pabo guide koro

("Where do I find the code to enter here? Guide me.")

**Result:** pointed to the code in the `gh auth login` output line "One-time code (…) copied to
clipboard"; the login was still waiting in the background, so the code was still valid.

---

### 9 — 2026-12-09 · Repository created

> https://github.com/jubayed004/optimistic-notice-board

**Result:** checked the repo (public, empty) and the local git remote; next is Step 1 when I say.

---

### 10 — 2026-12-09 · Why I commit myself

> ami nije commit korbo karon tumi commit korle dekhai je commit by anthopic ba claude aita to
> dekhle amake nagative dekhabe tai nah?

("I'll commit myself, because if you commit it shows 'commit by Anthropic/Claude', and that would
look negative for me, right?")

**Result:** explained that AI use is already disclosed by this log (the brief asks for it), so the
commit author isn't what reviewers judge; what matters is that I review and understand every change.

---

### 11 — 2026-12-09 · How should I work?

> software engineer ta asole kivabe kaj kore age ki kore tar por ki kore tumi to jano tara asole ki
> caiche amake bolo amr asoile kivabe kaj kora uchit tumi bole mone koro ?

("How does a software engineer actually work — what first, what next? What are they really looking
for, and how do you think I should work?")

**Result:** advice only: the usual engineering loop, what the reviewers of this brief are likely
checking, and a per-step routine for me (read the diff, run it, ask why, then commit).

---

### 12 — 2026-12-09 · Commit now or after the work?

> ahe amr commit kore nei tar por baki kaj kore naki age kaj kore tar por korbo?

("Should I commit first and then do the rest, or work first and commit after?")

**Result:** recommended a first commit now (the `flutter create` scaffold plus the plan docs) as a
clean baseline, then one commit per plan step; gave the commands for me to run.

---

### 13 — 2026-12-09 · git status

> git status

**Result:** Claude ran `git status` (read-only): nothing staged yet, no remote yet, the brief PDF
not yet ignored; `.idea/` and `*.iml` correctly left out.

---

### 14 — 2026-12-09 · Where do I run the commands?

> kothai calabo

("Where do I run it?")

**Result:** explained: in the Claude Code prompt with a leading `!`, or in the macOS Terminal
without the `!`.

---

### 15 — 2026-12-09 · Running it here

> ok ekhanei ! diye chalacchi

("OK, I'm running it here with !")

**Result:** waited for the output to check the staged files.

---

### 16 — 2026-12-09 · GitHub says the email is in use

> Error adding jubayed.zicore@gmail.com: email is already in use eita dekhai

("GitHub shows this when I add the email.")

**Result:** the address belongs to another GitHub account; suggested setting this repo's author to
the `jubayed004` noreply address and amending the unpushed first commit.

---

### 17 — 2026-12-09 · What now?

> akhon ki korbo bolo

("Tell me what to do now.")

**Result:** checked the commit author and push state, gave the next command.

---

### 18 — 2026-12-09 · Start Step 1

> plan e ja ache tai thik, Step 1 shuru koro

("What's in the plan is fine, start Step 1.")

**Result:** Q1–Q4 settled as proposed in `PLAN.md` § 0; Step 1 (project setup) carried out.

---

### 19 — 2026-12-09 · Commit it

> commit koro

("Commit it.")

**Result:** Claude asked first (I had said I commit myself); I declined and ran the commit and
push myself: `2b48208`.

---

### 20 — 2026-12-09 · Why the .gitkeep files?

> '/Users/zicore/notice_101/test/features/notices/.gitkeep'ei golo kno rakhcho ei golo deleted korle
> ki somosa?

("Why did you keep these .gitkeep files? What's the problem if I delete them?")

**Result:** explained they only keep empty folders in git; each one goes away when its folder gets a
real file.

---

### 21 — 2026-12-09 · Start Step 2, explain first

> ok thik ache, Step 2 shuru koro jai korba amke l10 onojai bojhaia tar por korba tumi to bojhte
> parcho aita kno bolchi right ?

("OK, start Step 2. Whatever you do, explain it to me simply first, then do it. You understand why
I'm asking, right?")

**Result:** Claude explained Step 2 in plain words (what each piece is and why), then built it.

---

### 22 — 2026-12-09 · Explain the code itself

> sohoj bhashay bujhuye mane bojhi nai asole tumi ki bolte caccho ?ami bolchi amake bojhabe code
> tumi jevabe korte caccho oi vabe koro

("I didn't get what you mean by 'explain in simple words'. What I'm saying is: explain the code to
me — build it the way you think is right, and explain it that way.")

**Result:** from Step 3 on, Claude builds the code as it judges best and walks through the code
itself: each file, the key lines, and why they are written that way.

---

### 23 — 2026-12-10 · Where did we stop, what's next?

> tumi jno kal amra kon porjonto kaj korchilam akhon amra ki soro korbo ?

("Do you know how far we got yesterday? What do we start now?")

**Result:** Claude summarised the state (Steps 1–2 done and pushed) and proposed Step 3 (domain layer) next.

---

### 24 — 2026-12-10 · Start Step 3

> hya step 3 soro koro

("Yes, start Step 3.")

---

### 25 — 2026-12-10 · Pasted the first two git commands

> git add -A
> git status

---

### 25 — 2026-12-10 · Start Step 4

> setp 4 soro kora jak akhon

("Let's start Step 4 now.")

---

### 26 — 2026-12-10 · Start Step 5

> setp 5 shuru koro

("Start Step 5.")

---

### 27 — 2026-12-10 · Run flutter analyze

> flutter analyze

("Run flutter analyze.")

---

### 28 — 2026-12-10 · Start Step 6

> step 6 shuru koro

("Start Step 6.")

---

### 29 — 2026-12-10 · Step 5 committed, start Step 6

> done, step 6 shuru koro

("Done, start Step 6.")

---

### 30 — 2026-12-10 · Start Step 7

> setp 7 shuru koro

("Start Step 7.")

---

### 31 — 2026-12-10 · Step 6 committed, start Step 7

> done, step 7 shuru koro

("Done, start Step 7.")

---

### 32 — 2026-12-10 · Start Step 8 (bonus)

> step 8 shuru koro

("Start Step 8.")

**Result:** Claude builds the three bonus features one at a time, one commit each — first the
category filter.

---

### 33 — 2026-12-10 · Category filter committed

> commit done

("Commit done.")

**Result:** Claude starts bonus 2: swipe a card to mark it read or unread, with Undo.

---

### 34 — 2026-12-10 · Go on with the attachment chip

> koro

("Do it.")

**Result:** the swipe bonus was staged but not yet committed, so Claude asked for that commit
before starting the attachment chip.

---

### 35 — 2026-12-10 · Swipe committed, start the attachment chip

> done, attachment chip shuru koro

("Done, start the attachment chip.")

---

### 36 — 2026-12-10 · Attachment chip committed, start Step 9

> done, step 9 shuru koro

("Done, start Step 9.")

---

### 37 — 2026-12-10 · Real screenshots and video

> accha tumi je screen short tar por video dicho ei golo kiso dekh jache nah tumi real golo dau mioa?

("The screenshots and video you listed — nothing shows. Can you make the real ones?")

**Result:** Claude made them on the iPhone 16 simulator with `integration_test` (a screenshot
tour and a 29 s recorded demo, `tool/record_demo.sh`). On the way: `connectivity_plus` held
below 7.1 (needs Xcode 26), and the Undo snackbar now times out (`persist: false`).

---

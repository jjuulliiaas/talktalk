# TalkTalk — AI vocabulary trainer for developers

> Type a word → Gemini fills in the meaning, an example and the category →
> spaced repetition brings it back when you're about to forget it.

TalkTalk is an offline-first Flutter app (iOS-style UI) for Ukrainian-speaking
developers and students who learn English from real reading: documentation,
articles, code reviews.

<p align="center">
  <img src="media/demo.gif" width="320"
       alt="Typing a term, Magic Fill filling the definition, sentence, cloze and category, and the new card appearing in the list">
</p>

## The problem

Words you meet while reading get lost. Writing a translation, an example and a
category for every word by hand is tedious, so most words never reach your
notes — and a word without review is forgotten within days.

## What I built with AI

**Magic Fill**: you type only the term, Gemini returns a Ukrainian definition
(by meaning, never word by word), a short real-world sentence and a category.
The app builds the fill-the-gap quiz sentence itself and schedules reviews.

The interesting part is not the API call, but making a non-deterministic model
reliable enough for a product:

```mermaid
flowchart LR
    T[term] --> K{API key?}
    K -- no --> NK[noKey: fill in manually]
    K -- yes --> G[Gemini REST<br/>system prompt v2<br/>+ JSON response schema]
    G --> P[parser:<br/>shape & types]
    P --> V[validator:<br/>product rules]
    V -- ok --> C[buildCloze locally] --> S[(SQLite)]
    V -- bad --> R{temporary?<br/>serverError / timeout /<br/>badResponse}
    P -- bad --> R
    R -- yes, once --> G
    R -- no --> F[clear message,<br/>manual input stays]
```

- **Structured output.** Gemini must return exactly three fields; the category
  is an enum in the response schema.
- **Validation in pure Dart.** Fields are non-empty, the category is known and
  the sentence contains the term in the exact form typed — otherwise the cloze
  can't be built and the answer is rejected.
- **AI only where intelligence is needed.** The cloze (`[___]` sentence) is
  built locally from the example, not asked from the model: deterministic,
  testable, works offline and for manual input.
- **Typed failures.** `sealed class AiResult` → `AiSuccess(data)` or
  `AiFailure(reason)` with 7 reasons (`noKey`, `offline`, `timeout`,
  `invalidKey`, `rateLimit`, `serverError`, `badResponse`); each has its own
  message in the UI. The user's typed text is never overwritten and saving a
  word never depends on AI.
- **Retries based on data.** My first real run had 3 temporary failures out of
  8 requests while successful answers took ≤ ~1.1 s, so the app uses an 8 s
  timeout and exactly one retry for temporary failures only.
- **Prompt injection.** Rules go to `systemInstruction`, the term is sent as a
  separate user message; anything odd still has to pass the validator.

## Results

`tool/eval_magic_fill.dart` runs 25 fixed terms (10 tech, 5 academic,
6 idioms, 4 general) through the real pipeline.
Full reports: [v1](eval/magic_fill_v1.md), [v2](eval/magic_fill_v2.md).

| Metric | Prompt v1 | Prompt v2 |
|---|---|---|
| Valid answer on the first attempt | 100% | 100% |
| Category matches expectation | 88% | **92%** |
| Definition starts lowercase, no final period | ~56%¹ | **100%** |
| Definition ≤ 10 words / sentence 8–15 words | 100% / 100% | 100% / 100% |
| Latency, median / slowest | 731 / 1143 ms | 733 / 1150 ms |

¹ Counted by hand from the v1 console log (18 of 25 answers); the metric was
added in v2.

What changed in v2: a formatting rule for definitions and an explicit rule for
academic vocabulary. The examples in the prompt deliberately use words that are
**not** in the eval set, so the eval isn't "taught to the test".

Honest limits: 25 terms and one run per version; the model is
non-deterministic, so ±1–2 category differences can be noise. Remaining
mismatches are trade-offs of my own rule "prefer the technical meaning"
(`paradigm` → Tech & CS).

## Architecture

Feature-first Clean Architecture; dependencies point inward, the domain is
plain Dart with no Flutter, SQLite or HTTP imports.

```
lib/
  core/                     database, secure key storage, theme, shared widgets
  features/vocabulary/
    domain/                 entities, WordRepository (interface), pure rules:
                            buildCloze, validateMagicFill, scheduleNextReview
    data/                   SQLite datasource + WordModel, Gemini datasource
                            (prompt, parser), WordRepositoryImpl
    presentation/           WordsProvider, MagicFillProvider, screens, widgets
```

- **State:** `provider` (`ChangeNotifier`); one `notifyListeners()` per state
  change; state is read-only outside the provider.
- **Storage:** SQLite as the source of truth; the Gemini key lives in the
  iOS Keychain / Android Keystore (`flutter_secure_storage`).
- **Spaced repetition:** 1 → 3 → 7 → 14 days, "I forgot" → back to level 0 in
  4 hours. A pure function with `now` as a parameter — and a test that catches
  the interval bug my first version had.
- **Dependency injection** through constructors (database, HTTP client, key
  storage), wired once in `main.dart`, so every layer is tested with fakes.

## Tests

57 tests, no emulator needed: domain rules, the Gemini parser, HTTP error
mapping with a mock client (status codes, timeout, offline, UTF-8 decoding — a
real bug the tests found), SQLite round-trips on an in-memory database,
repository retries with a fake Gemini, and the provider.

```bash
flutter test
```

## AI-assisted development

I built TalkTalk together with Claude Code and treated it like a teammate whose
code I review, not like an autocomplete:

- `CLAUDE.md` — project rules (layers, Provider, SQLite, AI rules, simplicity)
  that the assistant reads in every session. Some rules came from my own code
  review: e.g. "no code for future features" after I rejected an
  over-engineered first version of `WordEntry`.
- `.claude/agents/flutter-reviewer.md` — a review agent I run on the diff
  before committing.
- A strict `analysis_options.yaml` for everything a linter can check.
- Decisions with reasons and rejected alternatives are logged as I go.

I wrote the product concept, the designs, the design system and architecture,
the prompt requirements and parts of the code (the AI response validator,
`WordModel`, `WordsProvider`); the rest was drafted with Claude and reviewed,
simplified and tested by me.

## Run it

Requires Flutter (Dart ≥ 3.12) and a free Gemini API key from
[Google AI Studio](https://aistudio.google.com).

```bash
flutter pub get
flutter run
```

Open **Settings**, paste the key, then **+ → type a word → ✨ Magic Fill**.
The key stays on the device; only the typed term is sent to Gemini. (On the
free tier Google may use requests to improve its products — another reason
nothing personal is sent.)

Eval and a quick manual check from the terminal:

```bash
read -s GEMINI_API_KEY && export GEMINI_API_KEY   # not saved in shell history
dart run tool/eval_magic_fill.dart
dart run tool/try_magic_fill.dart trade-off "break the ice"
```

## Next steps

- Practice screen on top of the existing scheduler; Undo after swipe-to-delete.
- A "Business" category: real words from my English course (shareholders,
  outsourcing) end up in Tech & CS.
- Prompt v3: in rare cases the v2 formatting rule leaks into the example
  sentence (lowercase, no period) — add a sentence-format metric to the eval.
- Offline queue: save without network, enrich later in a batch.
- Use the sentence where the user met the word to pick the right meaning.
- Longer review intervals (14 → 30 days).
- Optional sync (e.g. Supabase) and a server-side proxy for the API key.
- Mini-games from the designs (Speed Match).

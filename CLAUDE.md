# TalkTalk — project rules for AI assistants

TalkTalk is an offline-first English vocabulary trainer (Flutter, Cupertino UI).
The user saves a word, Gemini fills in the rest ("Magic Fill"), and spaced
repetition brings the word back at the right time.

Product and design context lives in `docs/` (Ukrainian). Read
`docs/PRODUCT_CONCEPT.md` before changing UX or loading/error states.

## Working agreement

- At the start of every session, read `docs/PLAN.md` (current plan and
  checklist) and `docs/DECISIONS.md` (decisions and their reasons).
- When a plan task is finished, mark it `[x]` in `docs/PLAN.md`.
- When we make or change a decision, add an entry at the top of
  `docs/DECISIONS.md` (decision, why, what we rejected).
- Make small, focused changes. One logical change = one commit.
- Never commit, push or run destructive git commands. The developer reviews the
  diff and commits herself.
- Explain non-obvious decisions in the reply, not in long code comments.
- Interview mode (default): after each change, explain it the way the
  developer would explain it in a technical interview. Cover what was done,
  why this approach, what alternatives were rejected, and the trade-offs.
  End with 1-2 likely interview questions about the change and short answers.
  Explanations to the developer are in Ukrainian; code, comments and commit
  messages stay in English.
- If a request conflicts with these rules, say so before writing code.
- After changing code, run `flutter analyze` and `flutter test`.

## Stack

- Flutter + Dart 3 (latest stable), Cupertino widgets only (no Material UI).
- State: `provider` (`ChangeNotifier`).
- Storage: `sqflite` (local, source of truth). No remote sync for now.
- AI: Gemini REST API over `http` (not the deprecated `google_generative_ai`).
- Secrets: Gemini API key in `flutter_secure_storage`, never in code or git.

## Architecture (feature-first Clean Architecture)

```
lib/
  app/                    app root, tab navigation
  core/                   theme tokens, shared widgets, database, utils
  features/<feature>/
    domain/
      entities/           data types (WordEntry, WordAiData, AiResult)
      services/           pure business rules (buildCloze, ReviewScheduler,
                          AI response validator)
      repositories/       repository interfaces
    data/                 datasources, models (DTOs), repository impls
    presentation/         providers, screens, widgets
```

Dependency rules (hard):
- `domain/` imports only Dart core and other `domain/` code. No `package:flutter`,
  no `sqflite`, no `http`, no `data/` or `presentation/`.
- `data/` implements `domain/` interfaces. Models convert to/from entities
  (`toEntity()` / `fromEntity()`); entities never know about SQL or JSON.
- `presentation/` depends on domain interfaces, never on `data/` classes.
  Wiring of concrete implementations happens only in `main.dart` / `app/`.
- Features do not import each other's `data/` or `presentation/`.
- `core/` is only for code shared by several features and free of product
  rules (theme, widgets, database setup). Feature logic never goes to
  `core/utils`, even if it looks like a "helper".
- Tests mirror `lib/` paths (`lib/a/b.dart` -> `test/a/b_test.dart`).

## Simplicity (the developer's rules, from code review)

Code must look like what an experienced Flutter developer would write by hand
for production, not like generated code.

- YAGNI: write only what the current task needs. No "just in case" code,
  no helpers, flags or parameters for future features.
- Prefer the plain, idiomatic solution (e.g. a standard `copyWith` with `??`)
  over a clever one. Add complexity only when a real case requires it, and
  say which case.
- Comments only where behaviour is not obvious from names (the "why", never
  the "what"). No comments that repeat the code, no doc comment on every field.
- No defensive duplication: validate or normalize data once, at the boundary
  (form, parser, data layer), not again in every getter.
- Tests check behaviour that matters, not language mechanics. A few clear
  tests beat many trivial ones.
- If a simpler version exists, propose it first.

## Dart style

- Package imports only (`package:talktalk/...`), no relative imports.
- `const` wherever possible; `final` for locals that are not reassigned.
- Return multiple values with Records: `({WordAiData data, int tokens})`.
  Do not create a wrapper class just to return two values.
- Model outcomes that can fail with a `sealed class` (e.g. `AiResult` with
  `AiSuccess` / `AiFailure(AiFailureKind kind)`), handled with exhaustive
  `switch`. No `({T? data, String? error})` pairs that allow impossible states.
- Never show raw exception text (`'$e'`) to the user. Map errors to a kind,
  map kinds to UI copy.
- Time is a parameter: pure logic takes `DateTime now` instead of calling
  `DateTime.now()`, so it can be tested.
- Immutable entities with `copyWith`. No mutable public fields.
- No `print`; use `debugPrint` only temporarily, never in a commit.
- Use theme tokens (`AppColors`, `AppSpacing`, `AppRadii`, `AppTypography`).
  No hard-coded colors, paddings or font sizes in widgets.

## Provider rules

- One `notifyListeners()` per state transition. Do not call it twice in a row
  or before an `await` and again right after without a state change between.
- Do not reset unrelated state when loading (e.g. reloading words must not
  clear the search query).
- Guard async results against staleness: if a newer request started, ignore the
  older response (search, Magic Fill).
- One responsibility per provider: the word list and Magic Fill are separate.
- Optimistic updates must roll back if the repository call fails.
- Providers are created once in the widget tree, never inside `build()`.

## SQLite

- Schema changes go through versioned migrations in `onUpgrade`; never edit
  `onCreate` alone for an existing column.
- Column names live in constants, not string literals in queries.
- Always use `whereArgs`; never interpolate user input into SQL.

## AI (Gemini) rules

- Request structured JSON with a response schema; parse into a typed model.
- Validate every response in pure Dart (domain): non-empty fields, cloze
  contains the `[___]` gap, example contains the term, category is a known value.
- On validation failure: at most one repair retry, then fall back to manual
  input. Never block saving a word on AI.
- Every call has a timeout and can be cancelled; late responses are ignored.
- Magic Fill never overwrites text the user has already typed.
- Prompts are versioned constants (`promptVersion`); changing a prompt means
  bumping the version and re-running the eval script.
- The user's term is passed as data, clearly delimited from instructions.

## Testing

- Every pure domain function gets unit tests (scheduler, cloze builder,
  AI response validator/parser).
- Repositories are tested with fake datasources.
- Test names describe behaviour: `'mastered word moves to next level'`.

## Commits

English, imperative, short summary line (≤ 72 chars), e.g.
`Add ReviewScheduler with unit tests`.

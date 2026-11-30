# TalkTalk

A Flutter app for learning English words. You type a word, Gemini fills in the
meaning in Ukrainian, an example sentence and a category, and the app reminds
you to repeat the word later.

<p align="center">
  <img src="media/demo.gif" width="320"
       alt="Typing a word, Magic Fill filling the fields, and the new card in the list">
</p>

## Why I made it

I'm a Flutter developer and I learn English from documentation, articles and my
English course. New words got lost all the time, because writing a translation
and an example for every word by hand takes too long. So I made an app where I
only type the word and the rest is filled in for me.

## What is interesting here

- AI answers are checked before they get into the app. The model returns JSON
  with a fixed schema, then my validator checks that nothing is empty, the
  category is one of ours and the example really contains the word.
- If something goes wrong (no key, no internet, timeout, bad answer), the user
  sees a clear message and can still save the word by hand.
- The quiz sentence with a gap is made by the app, not by AI. It's simple text
  work, so there is no reason to ask a model for it.
- I measured the quality instead of guessing. 25 test words, two versions of
  the prompt: 100% valid answers, about 0.7 s per answer, category accuracy
  went from 88% to 92% and definition formatting from ~56% to 100% after v2.

## Run it

You need Flutter (Dart 3.12+) and a free Gemini API key from
[Google AI Studio](https://aistudio.google.com).

```bash
flutter pub get
flutter run
```

Open Settings, paste the key, then press + and try Magic Fill. The key stays on
the device (Keychain/Keystore), only the word itself is sent to Gemini.

<details>
<summary>How Magic Fill works</summary>

```mermaid
flowchart LR
    T[word] --> K{API key?}
    K -- no --> NK[message: add a key or fill in by hand]
    K -- yes --> G[Gemini, prompt v2 + JSON schema]
    G --> P[parser]
    P --> V[validator]
    V -- ok --> C[build quiz sentence] --> S[(SQLite)]
    V -- bad --> R{temporary problem?}
    P -- bad --> R
    R -- yes, one retry --> G
    R -- no --> F[message, user input stays]
```

- The prompt rules go to `systemInstruction` and the word goes as a separate
  message, so text inside the word is not treated as instructions.
- Results are a sealed class: `AiSuccess(data)` or `AiFailure(reason)`, with 7
  reasons. Each reason has its own message on the screen.
- My first real run had 3 temporary errors out of 8 requests, and good answers
  came in about 1 s. Because of that the app waits 8 s and retries once, only
  for temporary errors (server error, timeout, bad answer).
- Magic Fill never overwrites what the user already typed.

</details>

<details>
<summary>Eval results</summary>

`tool/eval_magic_fill.dart` sends 25 fixed words (10 tech, 5 academic, 6
idioms, 4 general) through the real pipeline. Full reports:
[v1](eval/magic_fill_v1.md), [v2](eval/magic_fill_v2.md).

| | Prompt v1 | Prompt v2 |
|---|---|---|
| Valid answer on the first try | 100% | 100% |
| Category matches what I expected | 88% | 92% |
| Definition starts lowercase, no period | ~56% (counted by hand) | 100% |
| Definition up to 10 words, sentence 8-15 words | 100% | 100% |
| Median / slowest answer | 731 / 1143 ms | 733 / 1150 ms |

In v2 I added a formatting rule and a rule for academic words. The example words
in the prompt are not from the test set, otherwise the numbers would be too
optimistic.

To be honest, 25 words and one run is a small test, and the model answers a bit
differently each time, so one category up or down can be just noise. Some
"mistakes" come from my own rule to prefer the technical meaning of a word
(for example `paradigm` goes to Tech & CS).

```bash
read -s GEMINI_API_KEY && export GEMINI_API_KEY
dart run tool/eval_magic_fill.dart
```

</details>

<details>
<summary>Architecture and tests</summary>

Feature-first Clean Architecture. The domain layer is plain Dart, without
Flutter, SQLite or HTTP.

```
lib/
  core/                  database, key storage, theme, shared widgets
  features/vocabulary/
    domain/              entities, WordRepository, rules (cloze, validator,
                         spaced repetition)
    data/                SQLite, Gemini (prompt, parser), WordRepositoryImpl
    presentation/        providers, screens, widgets
```

- State management with `provider`.
- SQLite is the source of truth, the app works offline (only Magic Fill needs
  internet).
- Spaced repetition: 1, 3, 7, 14 days, and "I forgot" brings the word back in
  4 hours.
- Dependencies go through constructors and are created once in `main.dart`, so
  everything can be tested with fakes.

57 tests, no emulator needed: domain rules, the Gemini parser, HTTP errors with
a mock client (one test found a real UTF-8 bug), SQLite on an in-memory
database, retries and the provider.

```bash
flutter test
```

</details>

<details>
<summary>How I worked with AI</summary>

I built TalkTalk together with Claude Code. I wrote the concept, the designs,
the design system and the architecture, the prompt requirements and some of the
code (the AI answer validator, `WordModel`, `WordsProvider`). The rest Claude
drafted, and I reviewed it, simplified it and tested it.

- `CLAUDE.md` has the project rules. Some of them came from my reviews, for
  example "no code for future features" after I rejected a too complicated
  first version of `WordEntry`.
- `.claude/agents/flutter-reviewer.md` is a review agent I run before commits.
- A strict `analysis_options.yaml` covers everything a linter can check.

</details>

## What's next

- Practice screen (the logic is ready, the UI is not) and Undo after delete.
- A Business category, because many words from my English course end up in
  Tech & CS.
- Prompt v3: sometimes the formatting rule from v2 also changes the example
  sentence.
- Offline queue: save without internet and fill in later.
- Use the sentence where I met the word to pick the right meaning.
- Maybe sync with Supabase and a small games from my designs.

# Magic Fill eval — prompt v1, gemini-3.5-flash-lite (2026-11-29)

25 terms: 10 tech, 5 academic, 6 idioms, 4 general. One request per term,
plus one retry for temporary failures (as in the app).

| Metric | Result |
|---|---|
| Valid on the first attempt | 100% (25/25) |
| Valid after one retry (what the user gets) | 100% (25/25) |
| Cloze can be built (term used exactly) | 100% (25/25) — enforced by the validator |
| Category matches expectation | 88% (22/25) |
| Definition ≤ 10 words | 100% (25/25) |
| Definition starts lowercase, no final period | ~56% (10 of the 18 answers visible in the console log; metric added in v2) |
| Sentence 8–15 words | 100% (25/25) |
| Latency, median / slowest (successful first attempts) | 731 ms / 1143 ms |
| First-attempt failures | none |

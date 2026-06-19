# Interview — 2026-06-18 — News App

Three artifacts from the system design + live coding interview for a Senior Flutter Developer role.

## Contents

| File | What it is |
|---|---|
| `solution.zip` | What I built live in the 90-min coding round. Clean architecture, Bloc, Hive, dartz, `Result<Error, Data>`, full file tree. |
| `what_id_do_with_more_time.zip` | The version I'd write without time pressure — same architecture, but tighter, with all the non-feature details (Hive TypeAdapter, Either mapping, lifecycle observers) done correctly. |
| `my_ai_rag_system.zip` | A side project: my `knowledge-garden` skill for [Hermes](https://github.com) — a Telegram bot that ingests URLs into an Obsidian vault with hybrid (vector + graph) RAG search. |

## What the interview asked

> Design a simple news app that aggregates articles from an API and allows users to engage with the content.
>
> - Browse/read news articles from a remote API
> - Like articles (persisted locally across restarts)
> - Auto-refresh in the background at appropriate intervals
> - Handle large article lists efficiently
> - Gracefully handle network failures; show previously fetched articles

System design: see the SD drawing I did live in the interview (saved in the recruiter's notes).
Implementation: see `solution.zip` (live) vs `what_id_do_with_more_time.zip` (ideal).

## Run

```bash
# Solution (live)
cd solution && unzip ../news_app.zip && cd news_app
flutter pub get
flutter run

# Reference
cd what_id_do_with_more_time && unzip ../08-news-app-mobile.zip && cd implementation/mobile
flutter pub get
flutter run

# RAG skill — see README inside
cd my_ai_rag_system && unzip ../my_ai_rag_system.zip
```

## Note

The SD round went well. The live coding was rougher than I'd have liked — Flutter syntax didn't come back as fast as it should have under time pressure. The reference shows the gap. Happy to walk through any of these or do a second take on the live coding.
# news-app-deliverables

Three artifacts from the system design + live coding interview for a Senior Flutter Developer role (2026-06-18).

## Contents

| Folder | What it is |
|---|---|
| `news_app/` | What I built live in the 90-min coding round. Clean architecture, Bloc, Hive, dartz, `Result<Error, Data>`, full file tree. |
| `news_app_reference/` | The version I'd write without time pressure — same architecture, but tighter, with all the non-feature details (Hive TypeAdapter, Either mapping, lifecycle observers) done correctly. |
| `knowledge_garden/` | Side project: my `knowledge-garden` skill for Hermes — a Telegram bot that ingests URLs into an Obsidian vault with hybrid (vector + graph) RAG search. See `knowledge_garden/README.md`. |

## What the interview asked

> Design a simple news app that aggregates articles from an API and allows users to engage with the content.
>
> - Browse/read news articles from a remote API
> - Like articles (persisted locally across restarts)
> - Auto-refresh in the background at appropriate intervals
> - Handle large article lists efficiently
> - Gracefully handle network failures; show previously fetched articles

## Run

```bash
# Live solution
cd news_app && flutter pub get && flutter run

# Reference
cd news_app_reference && flutter pub get && flutter run

# RAG skill — see knowledge_garden/README.md
```

## Note

The SD round went well. The live coding was rougher than I'd have liked — Flutter syntax didn't come back as fast as it should have under time pressure. The reference shows the gap. Happy to walk through any of these or do a second take on the live coding.
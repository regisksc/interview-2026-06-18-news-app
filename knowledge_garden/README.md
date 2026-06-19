# Knowledge Garden — my_ai_rag_system

Personal hybrid RAG (vector + graph) knowledge base. Ingests URLs into an Obsidian vault, surfaces relevant content via combined vector + graph search. Read `SKILL.md` for the canonical operational spec.

---

## Contents

```
my_ai_rag_system/
├── SKILL.md
├── references/   # 5 reference docs (IG carousel, RAG engine, graphify bugs, etc.)
└── demo/         # demo screenshots: telegram-ingestion.png, obsidian-vault.png
```

---

## Triggers

| Phrase | Effect |
|---|---|
| URL dropped in chat | Auto-ingest |
| `save` / `ingest` / `ask` / `search` | Manual prefix |
| `digest` / `digest this week` / `digest <category>` | Triage report |

---

## Mandatory installs

### Apps
- **Obsidian** — vault reader

### System tools (macOS)
```bash
brew install --cask obsidian ffmpeg tesseract node yt-dlp
```

### Python venv (Python 3.12, required)
```bash
~/.venvs/kg-rag/bin/pip install chromadb>=1.0 networkx pytesseract instaloader openai-whisper
pip install openai-whisper   # whisper CLI
```

> **Whisper** is required for audio/video transcription when captions or auto-subs aren't available. Use OpenAI Whisper API (`$0.006/min`) instead if you don't want the local install.

### Node globals
```bash
npm install -g playwright cloakbrowser
```

### Required host-side files (NOT in this zip)
- `<vault>/kg_rag/` Python package
- `<vault>/kg-search.py`, `kg-graphify.py`, `build-graph.py`, `reindex.py`
- `<vault>/scripts/extract_ig.py`
- `~/bin/extract_carousel.mjs`

### Required env vars
```bash
export OPENAI_API_KEY="..."         # or MINIMAX_API_KEY
export GEMINI_API_KEY="..."          # for build-graph.py
export TELEGRAM_BOT_TOKEN="..."
export KG_VAULT="$HOME/<your-vault-path>"
export KG_VAULT="$HOME/<your-vault-path>"
export KG_VENV="$HOME/.venvs/kg-rag"
```

### Required framework
- **Hermes** (preferred) or **OpenClaw** — loads the skill, routes channels
- Skill path: `~/.hermes/skills/openclaw-imports/knowledge-garden`

---

## Optional installs (workarounds exist)

| Tool | Fallback |
|---|---|
| CloakBrowser | Playwright alt-text only (slide 0) |
| Tesseract | Alt-text only |
| `firecrawl` | `web_fetch` |

---

## What it does

1. URL → detect type (YT/IG/Twitter/article/PDF)
2. Extract via canonical tool: YT subs, IG carousel (CloakBrowser + OCR), Twitter markdown, articles via web_fetch
3. LLM produces researched report (title, summary, takeaways, deep-research section with working code per resource)
4. Write to `<vault>/Knowledge-Garden/<Category>/<Date> - <Title>.md`
5. Index in ChromaDB + kg-graphify.py --incremental (graph)
6. Confirm with one-line takeaway + graph connections

---

## Reading order

1. `SKILL.md` — canonical operational spec
2. `references/kg-rag-engine-existing-2026-06.md` — what's on disk + what's wired
3. `references/ig-carousel-cloakbrowser-extractor.md` — IG carousel pipeline
4. `references/kg-graphify-bugs.md` — graph + license gotchas
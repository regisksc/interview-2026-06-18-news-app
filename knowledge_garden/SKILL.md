---
name: knowledge-garden
description: |
  Personal hybrid RAG knowledge base (vector + graph). Use for: (a) URL ingestion (YouTube, Instagram reel/carousel, Twitter, articles, PDFs) with deep-research notes, (b) "what do I know about X?" queries — returns merged vector+graph context with citations, (c) digest of recent additions. Triggers: URL dropped in any chat, or message in Telegram topic named "knowledge-garden", or DM starts with "save" / "ingest" / "ask" / "search". The RAG layer (kg-rag-ask) auto-runs before answering any non-trivial question. The output is a researched, enriched report — not a summary.
---

# Knowledge Garden

Personal hybrid RAG system. Ingests content from URLs, organizes it into an Obsidian vault with rich categorization, extracts entity relationships into a knowledge graph, enables combined vector+graph search, and produces periodic digests of new additions.

**Skill evolution rule — do not self-enrich from ingested content.** The vault notes are for the user, not for this skill. A successful ingestion that mentions a tool does NOT mean that tool deserves a section in this skill. Only add or modify skill content when the change is required for the *purpose of this skill* — ingesting URLs, running RAG queries, producing digests. Generic tool lore, daemon quirks, or project-specific gotchas belong in their own vault notes or a dedicated skill, not here. Adding "useful complementary tools" sections from individual ingestions is the #1 way this skill has bloated in the past.

## Batching Rule

When processing URLs from Telegram, wait **5 seconds** before starting extraction on the first URL. During that window, collect all URLs that arrive. Then process them one at a time in order, with a single confirmation message at the end listing all ingested items.

## Vault

- **Path**: `/Users/regiskian/macbookm2pro-root`
- **Knowledge Garden root**: All ingested notes live under `Knowledge-Garden/` so they're visually isolated from manually-created notes in the vault. Obsidian watches the filesystem.
- **Structure**: `Knowledge-Garden/{Category}/{YYYY-MM-DD} - {Title}.md`
- **Tagging**: Frontmatter `tags:` field using YAML list format. Tags are hyphen-case, lowercase. Auto-generate 2-5 tags per ingested item.

## Ingestion Pipeline

**SILENT MODE — work entirely in background, confirm only on completion.** No progress messages, no "Processing...", no "Step 1 done" notifications. The skill executes end-to-end without user-facing output until the final confirmation.

### 1. Determine Content Type

| Signal | Type | Action |
|--------|------|--------|
| `youtube.com`, `youtu.be` | YouTube video | `yt-dlp` auto-subs → clean transcript → summarize |
| `instagram.com/reel` | Instagram Reel | Try `yt-dlp --dump-single-json` caption-only first. Only download + whisper if caption is thin or there's voiceover. |
| `instagram.com/p` | Instagram Carousel | Run `scripts/extract_ig.py` (3-tier: CloakBrowser → oEmbed → yt-dlp). See **Carousel Protocol** below. |
| `tiktok.com` | TikTok | `yt-dlp --dump-json` for description. Fallback: `web_fetch` on alternative frontends. |
| `twitter.com`, `x.com` | Tweet/thread | `web_fetch` with `extractMode=markdown`. Fallback: nitter.net or Firecrawl. |
| `.pdf` in URL | PDF | `nano-pdf` skill |
| Any other URL | Article/webpage | `web_fetch` with `extractMode=markdown` |

### 2. Extract Content

- **YouTube**: `yt-dlp --skip-download --write-auto-subs --sub-format vtt --output "%(id)s" <url>`, read the `.vtt`, pass text through model for clean transcript, delete the `.vtt` after.
- **Instagram Reels**: caption-only via `yt-dlp --dump-single-json --ignore-config <url>`. If thin, download + `whisper --model tiny --output_dir /tmp --output_format srt`, then combine caption + transcript.
- **Instagram Carousels**: see **Carousel Protocol** below.
- **Articles/pages**: `web_fetch` with `extractMode=markdown`.
- **PDFs**: `nano-pdf` skill.

### Carousel Protocol

Instagram carousels (image-only `/p/` URLs) embed text in images — no video to transcribe. **Primary method is `scripts/extract_ig.py`** which wraps a deterministic 3-tier fallback:

```bash
~/.venvs/kg-rag/bin/python /Users/regiskian/macbookm2pro-root/Knowledge-Garden/scripts/extract_ig.py "https://www.instagram.com/p/SHORTCODE/?img_index=2" --format human
```

Tier 1 (CloakBrowser + Playwright carousel) → Tier 2 (oEmbed + yt-dlp caption) → Tier 3 (`yt-dlp --dump-single-json`). Returns ALL slides raw — see **Pitfall: modal contamination** below.

**Caption in parallel** (always):

```bash
yt-dlp --dump-single-json --ignore-config "https://www.instagram.com/p/SHORTCODE/" 2>/dev/null | python3 -c "import sys,json; d=json.load(sys.stdin); print(d.get('description',''))"
```

**Decision tree** — escalate to the full extractor when:

- Caption is <80% complete → run full extractor
- Cover slide alt is concrete (project names, lists, numbers) → skip extractor
- Both thin or generic → run full extractor
- User dropped `?img_index=N` where N > 0 → run full extractor (alt-text path only sees slide 0)
- User pushed back on "I cannot read this carousel" → run full extractor

### 3. Analyze & Research (NOT just summarize)

A summary tells you what the video said. A report tells you what the thing actually is, how to use it, and why you should care.

After extracting raw content, produce:

1. **Title**: clear, descriptive, max 80 chars
2. **Executive Summary**: 3-5 sentences that sell the insight AND its significance
3. **Key Takeaways**: 3-7 bullet points with concrete facts, numbers, capabilities — no platitudes
4. **Category**: ONE from `ai-ml`, `product-design`, `startup-business`, `engineering`, `personal-growth`, `tools-workflows`, `media-culture`, `science-tech`, `finance-econ`
5. **Tags**: 2-5 hyphen-case tags
6. **Source metadata**: URL, author/creator, date published, content type
7. **Content quality**: if extraction was incomplete, add `## Content Quality` — but this is NOT an excuse to produce a thin note. If the source lacked content, research the THING it was about instead.
8. **Discovered resources**: scan for projects, tools, repos, papers, products, frameworks. List URLs/names for the deep research step. If the source is too vague, web-search the topic for likely candidates.

### 3.5. Deep Research (MANDATORY)

This step is what separates a useless bookmark from a knowledge asset. For each discovered resource:

**GitHub repos** — first choice: `curl -s "https://api.github.com/repos/{owner}/{repo}"` for stars/forks/language/license/pushed_at. Fallback: scrape HTML, parse `class="Counter">N</span>`. **Always retry the README** with `curl -sL --max-time 15` (DNS cold-start can take 10-15s). Try both `main` and `master` branches. For repos with empty default-branch README, try `develop`, `docs/README.md`. Extract description, star count, language, license, last update, open issues. **Pitfall: `spdx_id: "NOASSERTION"` is often a false negative** — verify by fetching the LICENSE file directly when license matters:

```bash
curl -sL "https://raw.githubusercontent.com/{owner}/{repo}/main/LICENSE" 2>/dev/null | head -5
```

If the file starts with "MIT License" / "Apache License" / "BSD", the real license is known. Don't write a "license unclear" caveat when a 1-second curl resolves it.

**Tools/products/frameworks** — find the official landing page. Extract what it does in one sentence, pricing model, platform support, differentiators. Pull a working getting-started example. Check comparison pages.

**Papers/articles** — fetch abstract. Extract key finding, methodology, one notable result.

**Rules**: research at most 3 resources per note (prioritize the most central). If a resource is unreachable, try mirrors before giving up. Keep each resource 8-15 lines. Always include a working code snippet or CLI command. If the source was thin, the deep research section should be the MEAT.

### 4. Write to Obsidian

Create note at `{vault}/Knowledge-Garden/{Category}/{YYYY-MM-DD} - {Title}.md`. Create folders if missing. **Use today's date (ingestion date)** in the filename; the original publish date goes in frontmatter only.

```markdown
---
date: YYYY-MM-DD
source: <URL>
author: <name or "Unknown">
type: <article|video|tweet|thread|pdf|podcast>
category: <category-slug>
tags: [tag1, tag2, tag3]
ingested: <ISO timestamp>
---

# {Title}

## Executive Summary
{3-5 sentences}

## Key Takeaways
- concrete fact with number/name/capability
- ...

## Resources & Deep Dive

### {Resource Name} ({type})
- **What it is:** {one crisp sentence}
- **Link:** {URL}
- **GitHub Stats:** {stars, language, license, last updated — if applicable}
- **Pricing:** {free / freemium / paid / OSS}
- **Install:**
  ```bash
  {command}
  ```
- **Key features:**
  - ...
- **Working example:**
  ```{language}
  {real, runnable code from the actual repo/docs}
  ```
- **Why it matters:** {connection back to source + reader's interests}

## Source
{URL}
```

### 5. Index for Semantic Search

After writing the note, `memory_search` confirms availability. The note's path is the source of truth.

### 5.5. Update the Graph (MANDATORY, default after every ingestion)

```bash
cd /Users/regiskian/macbookm2pro-root/Knowledge-Garden
python3 kg-graphify.py --incremental "/Users/regiskian/macbookm2pro-root/Knowledge-Garden/{Category}/{YYYY-MM-DD} - {Title}.md"
```

Incremental: extracts nodes/edges from the new note, adds to `graphify-out/graph.json` without reprocessing existing notes, re-runs Louvain community detection, overwrites `graph.json` + `GRAPH_REPORT.md`. First ingestion (no existing graph) falls back to full build automatically.

### 5.6. Confirm to User

```
📥 {Title}
   {one-sentence takeaway — the "why this matters" line}
   🏷️ {category} · {#tag1 #tag2} · {word count}
```

If the graph found connections:
```
🕸️ Graph: {entity} --[{relation}]--> {target} ({source_note})
```
If 3+ connections, summarize: `🕸️ 5 connections in knowledge graph`. If high-signal, flag: `🔥 This connects to 3 things already in your vault.`

### 5.7. Multi-URL Burst Compression

When the user forwards multiple Instagram reels in a single burst (5-10 URLs within ~30s), don't run the full 90-second pipeline on each. Instead:

1. Batch caption extraction — `yt-dlp --dump-single-json` for all URLs in parallel (`&` or `;`). ~10-15s for 4-5 reels.
2. Read all captions in one parse — pipe through a single Python loop. Agent gets all titles/uploader info in one read.
3. **Skim-skip rule**: caption <100 chars and only hashtags/handles (pure engagement bait) → skip entirely. Note the skip in the report.
4. Run the full pipeline on survivors — deep research, note writing, graph update, confirmation. Sequential in a tight loop; graph-update after each is fast (incremental).
5. **One confirmation message at the end** — not N confirmations.

This pattern cuts wall-clock from ~6 minutes to ~90 seconds for a 4-reel burst.

### 5.7.1 Technical-paper topics → substitute sources

Some topics (paper-level ML techniques, novel architectures, theoretical frameworks) won't have substantive IG/TikTok coverage. If the dropped reel is a surface-level "explainer" with no paper refs and broken source links, skip the IG ingestion and research primary sources instead:

1. **GitHub API** — `api.github.com/search/repositories?q=<topic>&sort=stars` for the landscape
2. **arXiv** — `site:arxiv.org` DDG or the arXiv API. Two or three papers, recent ones
3. **YouTube** — long-form technical explainers (5-15 min). Verify with `yt-dlp --write-auto-sub --skip-download`
4. **Reddit** — DDG HTML scrape with `site:reddit.com` filter for working-stiff discussion

## Common Pitfalls

Patterns that recur across ingestion runs. Internalize these — they don't change session-to-session.

**Instagram carousel modal contamination.** IG modals on `/p/` posts capture slides from unrelated posts in the "more posts" rail. The wrapper returns N+ slides where N is the actual carousel length. **Filter by LLM evaluation of each slide's OCR text against the meta_caption's topic** — NOT file size or image dimensions (those are unreliable signals).

**News sites return JS preloader, not article body.** Major news sites (Cointelegraph, sometimes Forbes, Bloomberg) serve JS-rendered preloader HTML when fetched via `curl` or `web_fetch` — you get page chrome with no `<p>` tags with body text. Don't burn 5+ minutes retrying User-Agent strings — it's a JS challenge, not a UA block. Try `archive.ph/newest/<url>`, Wayback Machine, or `m.<domain>.com`. If the source is itself a news article (not the main topic), skip it — the project's GitHub README / official site is usually enough.

**Instagram CDN returns 12-byte stubs to direct download.** `instagram.fudi*.fbcdn.net` (and siblings) return 12-byte stub responses to `curl`/`wget` even with full browser headers. Do not retry with different User-Agent strings — it never works. Use `browser_navigate` + `browser_get_images` for alt text (IG's own accessibility OCR is often a complete first-class signal), or run the carousel extractor. This saves 30-60s of dead-end curl attempts.

**macOS `/tmp → /private/tmp` symlink breaks `tesseract`.** tesseract opens files via `fopen` C-level, which doesn't resolve symlinks. Symptom: `Error in fopenReadStream: failed to open locally` even though the file exists. **Always wrap paths in `realpath` before passing to tesseract.** The carousel extractor script handles this automatically; if writing your own invocation, do the same.

**Carousel viewer can fail to hydrate in headless mode.** Sometimes the modal never opens (no `[role="dialog"]`, no Next button). The extractor logs `click err:` and continues. **Recovery**: re-run the script — IG's anti-bot gives a different response on retry.

**Engagement-bait posts ("comment 'Link' to get the GitHub link").** Many aggregator accounts post carousels with vague captions and the actual project link gated behind a comment. These posts are overhyped and frequently misattribute the project. Flag in `## Content Quality`, cross-reference the actual project's GitHub stats, and write the note about the real project that matches.

**NetworkX `add_node()` / `add_edge()` signatures.** When adding nodes/edges with attributes from a dict, pass the ID as positional first arg, unpack attrs separately. `Graph.add_node(node_for_adding, **attrs)` — `G.add_node(**n)` fails with `TypeError: missing required positional argument`. Same for edges: strip `source`/`target` from the dict before `add_edge(src, tgt, **attrs)`.

**`kg-graphify.py --incremental` requires ABSOLUTE paths.** Passing relative paths raises `ValueError: '<rel>' is not in the subpath of '<root>'`. The script calls `p.relative_to(KG_ROOT)` and doesn't resolve the path first. `--query` accepts relative terms; only `--incremental` is strict.

**GitHub API rate-limits under agent load.** When the agent loop has been making many calls, the GitHub API can rate-limit or time out. Fallback: scrape the HTML page with `curl -sL "https://github.com/{owner}/{repo}"` and parse `class="Counter">N</span>` elements. License is in the sidebar (`<a href="...LICENSE">` link).

**GitHub `raw.githubusercontent.com` DNS cold-start.** First hit to `raw.githubusercontent.com/<owner>/<repo>/<branch>/README.md` can take 10-15s on DNS resolution. Don't treat the first 10s timeout as a 404 — retry with `curl -sL --max-time 15`. Always try both `main` and `master`; some repos put the README on `develop` or `docs/README.md`.

## Telegram Integration

Two modes, in priority order:

### A: Group topic (requires bot admin)
1. Create a Telegram group, add the bot as **admin** (needs read-messages permission)
2. In BotFather: `/setprivacy` → select bot → **Disable** (sees all messages, not just commands)
3. Enable Topics in Group Info → Edit
4. Create a topic called `knowledge-garden`
5. Any URL posted there triggers this skill

### B: Bot DM with prefix (no setup)
In the bot's direct chat, prefix with `save` or `ingest`:
```
save https://youtube.com/watch?v=abc123
ingest https://example.com/article
```

## RAG Mode — Auto-Retrieval (DEFAULT BEHAVIOR)

Before answering any non-trivial question, the agent MUST run `kg-rag-ask` first to ground the response in the user's vault. Hard rule, not a suggestion.

```bash
kg-rag-ask "what do I know about X?"           # hybrid (auto-routes)
kg-rag-ask --mode vector "tools like whisper"  # semantic only
kg-rag-ask --mode graph "alternatives to yt-dlp"  # graph only
kg-rag-ask --format context "Ollama"           # markdown for LLM
kg-rag-ask --format json "Ollama"              # structured for tools
kg-rag-ask --top-k 10 "Claude Code"            # more vector results
kg-rag-ask --reindex                           # rebuild vector index
kg-rag-ask --stats                             # show index stats
```

**How it works**: `QueryRouter` (in `kg_rag/router.py`) classifies queries by heuristic patterns. Vector: "what is X", "explain", "describe". Graph: "relates to", "connects to", "alternatives to", "depends on". Hybrid (default): short queries (≤3 words) and ambiguous queries. Override with `--mode` if auto-routing is wrong. Storage: ChromaDB at `<vault>/.chroma/` for vectors, NetworkX DiGraph in `knowledge-graph.json` for the graph. Citation format: `[Source: <note_title>](<vault_path>)` — use the path verbatim.

**Skip auto-retrieval** for: trivial acknowledgments, pure tool-execution requests, meta-questions about the skill itself, greetings.

**Venv isolation**: chromadb 1.x conflicts with mempalace's `chromadb<0.7` pin. **Always use `~/.venvs/kg-rag`** for kg-rag scripts. Never from `~/.agent-stack/venv/` or system Python.

**When to reindex**: after writing 5+ new notes, after any frontmatter change that affects chunking, or when queries start returning low-quality results. Single-note reindex ~1s; full reindex ~5s for 100 notes.

**Fallback** when kg-rag is unavailable: `python3 query-graph.py "<query>"` (older grep+graph CLI), or `python3 kg-graphify.py --query "<query>"` (graphify BFS, no vector), or grep the vault directly.

## Digest

Decision-support tool, not a generic dump. Helps triage what to read, discard, or act on.

**Triggers**: "digest" (last 7 days), "digest this week" / "digest since Monday" (calendar week), "digest last 3 days" / "digest yesterday" (specific window), "digest AI-ML" (filter one category), "digest unread" / "what haven't I looked at?" (never queried or referenced since ingestion).

```
📚 Digest: {window}

🔥 Priority (worth your time now):
- Title — one-line why it matters [category]

📖 Worth skimming:
- Title — one-line why [category]

🗑️ Probably skip:
- Title — reason it's thin/duplicate [category]

💡 Patterns I noticed: {optional — theme across saves}

Want me to expand on any?
```

**Classification**: Priority = novel insight, actionable technique, contradicts prior saves, high-signal source. Skim = solid but not urgent, reinforces existing knowledge. Skip = thin, heavily overlaps with existing vault. Always include the **patterns** section if a theme is detectable.

## Tool Requirements

- `yt-dlp` — YouTube subs, IG caption extraction, video downloads
- `instaloader` — IG carousel fallback (returns 403 on most carousels; extractor is primary)
- `tesseract` / `pytesseract` — OCR on carousel slides (use `realpath` for macOS `/tmp` symlink)
- `whisper` — audio/video transcription
- `ffmpeg` — audio extraction
- `cloakbrowser` — real Chromium 145 for IG carousel extractor
- `playwright` — Node bindings, imported from `/opt/homebrew/lib/node_modules/playwright/index.mjs`
- `kg-graphify.py` — full graphify pipeline, runs `--incremental` after each ingestion
- `scripts/extract_ig.py` — 3-tier IG extractor (`/reel/` + `/p/`)
- `~/bin/extract_carousel.mjs` — Tier 1 backend (CloakBrowser carousel)
- Built-in: `web_fetch`, `web_search`, `read`, `write`

## Category Folders

Create on first use, under `Knowledge-Garden/`:

| Slug | Folder |
|------|--------|
| `ai-ml` | `Knowledge-Garden/AI-ML` |
| `product-design` | `Knowledge-Garden/Product-Design` |
| `startup-business` | `Knowledge-Garden/Startup-Business` |
| `engineering` | `Knowledge-Garden/Engineering` |
| `personal-growth` | `Knowledge-Garden/Personal-Growth` |
| `tools-workflows` | `Knowledge-Garden/Tools-Workflows` |
| `media-culture` | `Knowledge-Garden/Media-Culture` |
| `science-tech` | `Knowledge-Garden/Science-Tech` |
| `finance-econ` | `Knowledge-Garden/Finance-Econ` |

## Example Flow

**User sends**: `https://www.youtube.com/watch?v=abc123` (open-source agent framework)

1. `yt-dlp --skip-download --write-auto-subs --sub-format vtt --output "/tmp/yt_abc123" <url>`
2. Read the `.vtt`, pass through model for clean transcript
3. Model produces title, summary, takeaways, category, tags, discovered resources
4. Deep research: fetch each discovered repo's GitHub README → install command, code example, license
5. Write to `~/macbookm2pro-root/Knowledge-Garden/{Category}/{today} - {Title}.md` with summary AND deep dive
6. Delete `/tmp/yt_abc123.vtt`
7. `python3 kg-graphify.py --incremental <absolute path>` to update the graph
8. Reply with one-line confirmation

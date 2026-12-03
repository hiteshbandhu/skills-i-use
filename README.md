# skills-i-use

A curated collection of skills, plugins, and tools that I use in my day-to-day workflow as a developer.

Built by [@hiteshbandhu](https://github.com/hiteshbandhu) — open for anyone to use, fork, or build on.

---

## Install with `npx skills`

Install skills into Cursor (and 50+ other agents) using the [Agent Skills CLI](https://github.com/vercel-labs/skills) ([skills.sh](https://skills.sh)):

```bash
# List installable skills from this repo
npx skills add hiteshbandhu/skills-i-use --list

# Install one skill into the current project
npx skills add hiteshbandhu/skills-i-use --skill ship-check

# Install globally (available across all projects)
npx skills add hiteshbandhu/skills-i-use --skill ship-check -g

# Target Cursor explicitly
npx skills add hiteshbandhu/skills-i-use --skill ship-check -a cursor

# Search the public skills directory
npx skills find ship check
```

The CLI discovers **54 skills** — 19 core skills under `skills/` plus **34** in the
[`ai-engineer-talks`](skills/ai-engineer-talks/) bundle plus **1** in the
[`streaming-ux`](skills/streaming-ux/) bundle plus **0** in the
[`learned`](skills/learned/) bundle (via
[`.claude-plugin/marketplace.json`](.claude-plugin/marketplace.json)):

```bash
# List all skills (core + ai-engineer-talks + streaming-ux + learned, grouped in output)
npx skills add hiteshbandhu/skills-i-use --list

# Install an AI engineer talks skill
npx skills add hiteshbandhu/skills-i-use --skill build-rag-search-stacks -a cursor

# Install the streaming-ux skill
npx skills add hiteshbandhu/skills-i-use --skill scroll-engineering
```

| Skill | Install |
|-------|---------|
| `architecture-review` | `npx skills add hiteshbandhu/skills-i-use --skill architecture-review` |
| `chat-failure-audit` | `npx skills add hiteshbandhu/skills-i-use --skill chat-failure-audit` |
| `create-a-skill` | `npx skills add hiteshbandhu/skills-i-use --skill create-a-skill` |
| `cross-model-review` | `npx skills add hiteshbandhu/skills-i-use --skill cross-model-review` |
| `cto-weekly-review` | `npx skills add hiteshbandhu/skills-i-use --skill cto-weekly-review` |
| `friction-audit` | `npx skills add hiteshbandhu/skills-i-use --skill friction-audit` |
| `learn-from-youtube` | `npx skills add hiteshbandhu/skills-i-use --skill learn-from-youtube` |
| `pdf-report` | `npx skills add hiteshbandhu/skills-i-use --skill pdf-report` |
| `raise-pr` | `npx skills add hiteshbandhu/skills-i-use --skill raise-pr` |
| `research-report` | `npx skills add hiteshbandhu/skills-i-use --skill research-report` |
| `ship-check` | `npx skills add hiteshbandhu/skills-i-use --skill ship-check` |
| `spec-grounded-design` | `npx skills add hiteshbandhu/skills-i-use --skill spec-grounded-design` |
| `ste100` | `npx skills add hiteshbandhu/skills-i-use --skill ste100` |
| `state-lifetime-decision` | `npx skills add hiteshbandhu/skills-i-use --skill state-lifetime-decision` |
| `ui-ux` | `npx skills add hiteshbandhu/skills-i-use --skill ui-ux` |
| `verify-like-a-user` | `npx skills add hiteshbandhu/skills-i-use --skill verify-like-a-user` |
| `reel-edit` | `npx skills add hiteshbandhu/skills-i-use --skill reel-edit` |
| `ig-carousel` | `npx skills add hiteshbandhu/skills-i-use --skill ig-carousel` |
| `remix-design-system` | `npx skills add hiteshbandhu/skills-i-use --skill remix-design-system` |

Full index of the **ai-engineer-talks** bundle: [`skills/ai-engineer-talks/README.md`](skills/ai-engineer-talks/README.md).

After install, invoke a skill with `@skill-name` in chat or `/skill-name` in Agent mode.

---

## What's in here

| Folder | What it contains |
|--------|-----------------|
| `skills/` | Reusable skill definitions and workflow prompts for AI agents |
| `plugins/` | Integrations, MCP servers, and tool extensions *(coming soon)* |
| `examples/` | Working configs and usage walkthroughs *(coming soon)* |

---

## Skills

Skill definitions that extend AI agents with specialised workflows. Each skill writes
output to `./skill-outputs/{skill-name}/` in your project (configurable via
`SKILL_OUTPUT_DIR`). See [skills/OUTPUT.md](skills/OUTPUT.md).

| Skill | What it does |
|-------|-------------|
| [`architecture-review`](skills/architecture-review/) | Structured ADR process — subagent persona debate, markdown ADR, optional HTML, decision registry. |
| [`cto-weekly-review`](skills/cto-weekly-review/) | Deep weekly engineering report — parallel data collectors, markdown + HTML, links ADRs from architecture-review. **Includes scripts.** |
| [`ship-check`](skills/ship-check/) | Pre-ship gate — lint, typecheck, tests, build, diff review, commit message draft. Never commits without confirmation. **Includes scripts.** |
| [`raise-pr`](skills/raise-pr/) | Change → merged PR — follows the repo's own commit/branch convention, drafts the PR body from the diff, watches CI, squash-merges when green. Direct-to-main / artifact / red-merge are hard gates. General/portable; optionally pairs with ship-check. |
| [`ui-ux`](skills/ui-ux/) | Product-aware UI/UX review and polish — Playwright verification, principles, checklist audits. |
| [`verify-like-a-user`](skills/verify-like-a-user/) | Build-and-verify loop for UI — measure the rendered page instead of the source, break it at four widths and on the click-through path, fix the root cause, re-measure. Ships a symptom → cause → fix catalogue of UI bugs that pass code review. |
| [`remix-design-system`](skills/remix-design-system/) | Lift the design system off sites you admire — measured tokens via `getComputedStyle`, curated DESIGN.md files first — then remix it into an original, better `DESIGN.md` (one scale, AA contrast, all states, dark mode) and apply it. Craft, never identity. **Includes scripts.** |
| [`pdf-report`](skills/pdf-report/) | Client-ready PDFs from HTML + headless Chrome — the print-CSS traps that silently clip content, inline SVG diagrams, hitting an exact page count, and the evidence discipline a client document needs. **Includes a template.** |
| [`research-report`](skills/research-report/) | Deep research on a new tech paradigm — architecture, philosophy, providers with real prices, and where it fits in your codebase — as a visual, shareable PDF. Parallel researchers, no duplication, renders via `pdf-report`. |
| [`ste100`](skills/ste100/) | Write explanations, documents and diagrams in ASD-STE100 Simplified Technical English (the aerospace controlled language) — intent → document type → trajectory, engineering diagram standards, Hairline and Blueprint styles. **Includes scripts.** |
| [`create-a-skill`](skills/create-a-skill/) | Author or improve repo skills — hard questions, reviewer subagents, validate, register. **Includes scripts.** |
| [`chat-failure-audit`](skills/chat-failure-audit/) | Turn a real transcript into a ranked, root-caused failure list — symptom → cause → layer, six failure classes, frequency × severity. |
| [`friction-audit`](skills/friction-audit/) | Find every place a flow makes the user do work the system could — classify the friction, design the automatic path, keep destructive actions safe. |
| [`spec-grounded-design`](skills/spec-grounded-design/) | Ground an integration in reality before coding — pull the spec, probe the live endpoint, reconcile (reality wins), output a design contract. |
| [`reel-edit`](skills/reel-edit/) | Raw phone footage → finished 9:16 reel on a Mac: concept-first workflow, beat grids, HTML-rendered motion type, on-device Apple Vision / Core ML / MLX models (mattes, subject lift, depth, pose), synthesised SFX, -14 LUFS mix, plus craft rules and 20+ edit recipes (incl. Blender motion design). **Includes scripts.** |
| [`ig-carousel`](skills/ig-carousel/) | Instagram carousels as one continuous panorama sliced into 4:5 slides: sticker cut-outs, bold type, tape and torn paper across seams, a hook first and one CTA last. Spec-driven renderer. **Includes scripts.** |
| [`state-lifetime-decision`](skills/state-lifetime-decision/) | Decide where new state lives — scope × durability — with isolation, staleness, growth-bound, and cache checks, then name the tradeoff. |
| [`learn-from-youtube`](skills/learn-from-youtube/) | Acquire a skill from expert YouTube talks — scope, rank credible videos, read captions with `yt-dlp` (never plays audio), timestamped learnings per video, then a cited skill with two sources per recommendation, installed in your own skills folder. Publishes only to a repository you own and configure, after a privacy check, and asks before commit or push. **Includes scripts.** |

#### Product-method pipeline

Four of the core skills chain into one workflow for shipping the *right* thing without
friction: **`chat-failure-audit`** (find what's broken) → **`friction-audit`** (remove the
friction) → **`spec-grounded-design`** (ground the fix in real API behavior) →
**`state-lifetime-decision`** (decide any new state) → **`architecture-review`** (for real
forks). Each hands off to the next; use them standalone or end-to-end.

### Skills with scripts

Eight skills ship scripts under `scripts/`. **Always read a script before running it** — review paths, env vars, and side effects. Do not run blindly.

| Skill | Scripts | What they touch |
|-------|---------|-----------------|
| [`cto-weekly-review`](skills/cto-weekly-review/) | `collect-git.sh`, `collect-ai-sessions.sh`, `collect-context.sh` | Git repos, AI session logs, shell history, file timestamps, optional `gh` |
| [`ship-check`](skills/ship-check/) | `ship-check.sh` | Project lint/typecheck/test/build commands, git status/diff |
| [`create-a-skill`](skills/create-a-skill/) | `validate-skill.sh` | Skill folder structure and conventions (read-only checks) |
| [`reel-edit`](skills/reel-edit/) | `ingest.py`, `beats.py`, `render_html.py`, `mix.py`, `encode.sh`, Swift Vision tools, `fx/*.py` | Your clips and a project dir you choose; compiles local Swift tools; headless Chromium; optional model downloads (whisper, Depth Anything, MLX detectors) |
| [`ig-carousel`](skills/ig-carousel/) | `carousel.py` | Reads your spec and images; writes slide JPEGs to the out dir you pass |
| [`ste100`](skills/ste100/) | `build_dictionary.py`, `ste_check.py` | Downloads the STE spec PDF to the temp folder and writes `dictionary/` in the skill; the checker only reads text |
| [`learn-from-youtube`](skills/learn-from-youtube/) | `fetch-transcripts.sh`, `privacy-check.sh` | Calls YouTube via `yt-dlp` for captions and metadata only (no media); writes to the output folder you pass. The privacy check only reads |
| [`remix-design-system`](skills/remix-design-system/) | `extract-tokens.js` | Runs inside a web page you open; reads the DOM and computed styles only, no network requests, writes nothing |

Each scripted skill documents its scripts in its README. When an agent proposes running one, double-check the command first.

### AI engineer talks

**34 skills** from [ingest-into-skills](https://github.com/hiteshbandhu/ingest-into-skills) — full index in [`skills/ai-engineer-talks/README.md`](skills/ai-engineer-talks/README.md).

Topics include RAG, evals, agents, harnesses, OpenAI/DeepMind/Microsoft, AIEWF 2024 tracks, Summit 2023, Europe 2026 keynotes, security, legal AI, OpenClaw, PM/leadership, inference, robotics, generative media, skills/MCP, and more.

From [ingest-into-skills](https://github.com/hiteshbandhu/ingest-into-skills); [create-a-skill](skills/create-a-skill/) hygiene before sync.

### Streaming UX

**1 skill** — [`scroll-engineering`](skills/streaming-ux/scroll-engineering/) audits a
streaming chat UI against the 15-point scroll engineering checklist: reader intent,
viewport control, layout stability, and accessibility. Credit: principles by
[@shadcn](https://x.com/shadcn/status/2070394918720221522).

### Learned skills

Skills composed on demand by [`learn-from-youtube`](skills/learn-from-youtube/) from expert
talks, each citing its videos with timestamps. They live in their own bundle so they don't
crowd the core list — index in [`skills/learned/README.md`](skills/learned/README.md).

---

## Plugins

Integrations and extensions for various tools. Each plugin lives in its own subfolder with setup instructions. *(Placeholder — contributions welcome.)*

---

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) for skill conventions, PR expectations, and quality bar.
PRs welcome — keep it practical.

---

## License

[MIT](LICENSE)

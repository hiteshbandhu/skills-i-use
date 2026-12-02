---
name: learn-from-youtube
description: >
  Acquires a new skill from expert YouTube talks when an agent lacks best practices
  for a practice or judgement question that official docs do not settle. Scopes the
  topic into 2-4 questions, finds 3-8 credible videos (conference and maintainer
  talks), reads their captions with yt-dlp without ever playing audio, writes one
  timestamped learning file per video, and composes a cited, actionable skill in
  skills-i-use format. Installs it in the user's own skills folder. Publishes to a
  repository only when the user has configured one they own, and asks before any
  commit or push. Use mid-task when unsure how practitioners do something, or on
  request: "learn best practices for X", "watch YouTube talks about X", "find talks
  on X", "acquire a skill for X", "turn these videos into a skill", "what do
  practitioners say about X", "I don't know the best way to X". Not for API facts
  (read the docs) or paradigm and vendor research (use research-report).
---

# Learn from YouTube

Scope → find → transcribe (silently) → learn per video → compose → validate → publish.
The result is guidance an agent can act on, with every claim linked to a video timestamp.

**Supporting files** (read when needed):
- [principles.md](principles.md) — source quality, synthesis, copyright, privacy. **Read before Step 2.**
- [sources.md](sources.md) — search commands, ranking table, browser fallback
- [templates/learning.md](templates/learning.md) — per-video learning file
- [templates/source-index.md](templates/source-index.md) — citation table for the composed skill
- [scripts/fetch-transcripts.sh](scripts/fetch-transcripts.sh) — captions via yt-dlp, rate-limit safe
- [scripts/privacy-check.sh](scripts/privacy-check.sh) — blocks private or copied material

**Scripts:** read each script before running it. `<skill-dir>` below is the absolute path of
this skill's folder (for example `~/.claude/skills/learn-from-youtube`); the working
directory is usually the user's project, so always call scripts by absolute path.

Output: `{SKILL_OUTPUT_DIR}/learn-from-youtube/<topic-slug>/` — see [../OUTPUT.md](../OUTPUT.md)

```
<topic-slug>/
├── scope.md                 # questions, candidates, ranking, picks
├── sources.tsv              # id, upload date, channel, duration, title (from the script)
├── failures.log             # every video that failed, and why
├── learnings/<video-id>.md  # one per video
├── brief.md                 # quick mode: 5-10 cited actions for the task at hand
└── skill/<skill-name>/      # the composed skill draft
```

Transcripts never go here. The fetch script keeps them in
`${TMPDIR:-/tmp}/learn-from-youtube/<topic-slug>/`, outside any repository, and they are
deleted after Step 5.

---

## Step 0 — Should YouTube answer this?

| Need | Use |
|------|-----|
| API signatures, flags, config keys, version facts | Official docs. Stop here. |
| A new paradigm, vendors, prices | `research-report` |
| How practitioners do it: trade-offs, failure stories, judgement | This skill |
| Both | Docs for facts, this skill for practice; cite both |

Check for an existing skill first: the user's installed skills folder and, when the user
has configured a skills repository (Step 7), that repository's skills. If one covers the
topic, use or extend it.

Check `yt-dlp --version`. Without it, use the browser fallback in
[sources.md](sources.md#browser-fallback), or stop and tell the user.

**Mode.**
- **quick** — mid-task with a narrow gap. 3 videos; stop fetching once 2 independent
  sources answer the scope questions. Write `brief.md`, apply it to the task, and offer the
  full skill afterwards.
- **full** — the user asked for a skill. 5-8 videos, Steps 1-7.

State the mode in `scope.md`.

---

## Step 1 — Scope

Write 2-4 concrete questions to `scope.md`. Good: "When should a migration take a
Postgres advisory lock, and which kind?" Bad: "Postgres locks".

Pick a `<topic-slug>` (kebab-case) and a skill name: an actionable verb phrase such as
`use-postgres-advisory-locks`, not a talk title. **Generalise**: no project, customer, or
file names from the current task go into the questions, queries, or names
([principles.md](principles.md#privacy)).

---

## Step 2 — Find videos

Follow [sources.md](sources.md): 2-3 `ytsearch15:` queries (or a web search), a date
lookup for the shortlist, then score with [principles.md](principles.md#source-quality).

Pick 3-8 videos (quick: 3). Requirements:
- at least 2 **independent** speakers (different people and organisations);
- prefer conference talks, maintainers, and recognised practitioners;
- skip clickbait, reuploads, AI-voiced compilations, and Shorts.

Record every candidate, its score, and why it was picked or rejected in `scope.md`. In full
mode, show the picks to the user before fetching; in quick mode continue.

---

## Step 3 — Transcripts (no audio, ever)

```bash
bash <skill-dir>/scripts/fetch-transcripts.sh -o "<out>/<topic-slug>" <id-or-url> ...
```

The script fetches one English caption track per video with `--skip-download`, sleeps
between videos, backs off on HTTP 429, writes `<id>.txt` with `[seconds]` markers to the
temporary transcripts folder it prints, appends metadata to `sources.tsv`, and lists
failures in `failures.log`. It never downloads or plays media, and it refuses a
transcripts folder that Git would track.

If a video fails and a browser tool is available, use the **browser fallback** in
[sources.md](sources.md#browser-fallback): mute the tab, then mute and pause every
`video` and `audio` element as the first page action, then read the transcript panel.

If a video still fails, record it, take the next-ranked candidate, and move on. On a
429 stop or a bot check, do not retry in a loop. **Never** write learnings for a video
whose transcript you did not read.

---

## Step 4 — Learn per video

Read each transcript in full, then write `learnings/<video-id>.md` from
[templates/learning.md](templates/learning.md):
- claims, techniques, numbers, and caveats, each with `https://youtu.be/<id>?t=<seconds>`;
- the publish date, and a staleness note per [principles.md](principles.md#staleness);
- your own words; a quote only when wording matters, under 15 words, attributed.

Mark which scope questions the video answers. If a question has no answer after all
videos, say so; do not fill the gap from memory.

With subagents, run one per video in parallel; give each this step, the template, and one
transcript path.

**Quick mode:** now write `brief.md` — 5-10 actions, each citing 2 sources where they
agree, and single-source points labelled. Apply it to the task, then continue with
Step 5 when the task allows, or offer it.

---

## Step 5 — Compose the skill

Write `skill/<skill-name>/` following [principles.md](principles.md#synthesis):

| File | Content |
|------|---------|
| `SKILL.md` | Frontmatter (name, third-person description with triggers), a decision tree, links. Under 120 lines. |
| `workflows.md` | Steps and checklists, each step cited `[src-001 @ 7:51](https://youtu.be/<id>?t=471)` |
| `source-index.md` | From [templates/source-index.md](templates/source-index.md): videos, dates, speakers, agreement, disagreements, staleness, gaps |
| `README.md` | What it covers, install, sources summary |

A recommendation needs **2 independent sources**; a single-source point goes under
"Single-source notes" in `workflows.md`. Where sources disagree, show both and say which
context favours each. Prefer the docs over a talk for facts the docs state.

Run the copy check **before** deleting transcripts:

```bash
bash <skill-dir>/scripts/privacy-check.sh "<out>/<topic-slug>/skill/<skill-name>" \
  -t "${TMPDIR:-/tmp}/learn-from-youtube/<topic-slug>"
```

Rewrite anything it reports as copied. Then delete the transcripts:
`rm -r "${TMPDIR:-/tmp}/learn-from-youtube/<topic-slug>"`. Keep them only if the user asks,
and never inside a repository.

---

## Step 6 — Validate

```bash
bash <skill-dir>/scripts/privacy-check.sh "<out>/<topic-slug>/skill/<skill-name>"
# when the create-a-skill skill is available:
bash <create-a-skill-dir>/scripts/validate-skill.sh "<out>/<topic-slug>/skill/<skill-name>"
```

Fix every `FAIL|`. Review every `WARN|`; fix it or note why it is safe. If the deny-list is
missing, ask the user for private terms to add (an empty file is allowed). **Do not
publish while the privacy check fails.** Without `create-a-skill`, check its rules by hand:
lowercase-hyphen name, `SKILL.md` and `README.md`, frontmatter, `SKILL.md` under 250 lines.
In full mode, run the reviewer subagents from `create-a-skill/reviewers.md` on the draft.

---

## Step 7 — Install and publish

1. **Install locally.** This is the default, and for most users the only step. Copy the
   draft to the user's own skills folder, for example `~/.claude/skills/<skill-name>/` or
   `~/.cursor/skills/<skill-name>/`. Ask before overwriting an existing folder.
2. **Publish only to the user's own repository, and only if they configured one.** Read
   `~/.config/learn-from-youtube/config`. Without a `repo=` line, stop after step 1 and tell
   the user they can add one. Never publish to the repository this skill came from, and
   never open a pull request against someone else's repository.

   ```ini
   # ~/.config/learn-from-youtube/config
   repo=/path/to/your/skills-repo   # a local clone you own
   dir=skills/learned               # where learned skills go inside it (this is the default)
   ```

3. **Check ownership before touching the repository.** Run
   `gh repo view --json owner,viewerPermission` in the clone. Continue only when
   `viewerPermission` is `ADMIN` or `WRITE`, and the owner is the signed-in user
   (`gh api user --jq .login`) or an organization the user names. A fork of someone else's
   skills repository counts as the user's own: commit to the fork, and never open a pull
   request upstream unless the user explicitly asks for one.
4. **Copy the skill in.** Check that the tree is clean, run `git switch -c feat/<skill-name>`,
   and copy the draft to `<dir>/<skill-name>/`. If the repository keeps a table of skills
   (a README in `<dir>`), add a row.
5. **Run the privacy check again** on the copy inside the repository, then show the file
   list, the validator output, and the privacy output.
6. **Ask "Commit?"** Commit only on an explicit yes, in the repository's own style.
7. **Ask separately** before pushing or opening a pull request. Treat the repository as
   public unless the user says otherwise.

Update `{SKILL_OUTPUT_DIR}/learn-from-youtube/index.md` (newest first):
`| Date | Topic | Mode | Skill | Videos ok/failed | Published? |`

---

## Edge cases

- **HTTP 429 or bot check** — the script stops and lists the rest as skipped. Wait 15+
  minutes or use the browser fallback; do not loop.
- **No captions** (music, non-English) — skip the video; never transcribe audio.
- **Fewer than 2 independent usable sources** — stop and report; offer docs-only guidance.
- **Private or NDA topic** — search with generic terms only, or stop.
- **Existing skill covers it** — extend that skill (`create-a-skill` improve mode).

---

## Invocation examples

```
@learn-from-youtube best practices for Postgres advisory locks
watch YouTube talks about WebAuthn conditional UI and make a skill
find talks on motion design for onboarding and learn it
turn these videos into a skill: https://youtu.be/... https://youtu.be/...
acquire a skill for writing good git commit messages (quick mode)
```

# Learn from YouTube

A skill-acquiring skill. When an agent hits a topic it has no best practices for, it
watches expert talks the quiet way: it reads their captions, never plays audio, writes a
timestamped learning file per video, and composes a new skill with every claim cited back
to a video and a timestamp. Then it installs the skill in your own skills folder. If you
configure a skills repository of your own, it can also add the skill there, asking before
any commit or push. It never opens pull requests against this repository or anyone else's.

Use it for practice and judgement: how people run advisory locks in production, how to
design WebAuthn conditional UI, how motion helps onboarding. For API facts, read the
official docs instead.

Output: `./skill-outputs/learn-from-youtube/<topic-slug>/`

## Usage

```
@learn-from-youtube best practices for Postgres advisory locks
watch YouTube talks about WebAuthn conditional UI and make a skill
I don't know the best way to do motion design for onboarding — learn it
acquire a skill for writing git commit messages (quick mode)
```

## How it works

1. **Scope** — 2-4 concrete questions; docs-or-YouTube check.
2. **Find** — 3-8 videos ranked on speaker credibility, venue, depth, and recency;
   clickbait and reuploads rejected.
3. **Transcribe silently** — `yt-dlp --skip-download`, one caption track, sleeps, and 429
   backoff; a muted browser fallback reads the transcript panel.
4. **Learn per video** — `learnings/<video-id>.md` with timestamp links. In quick mode
   (mid-task), it then writes a short cited `brief.md`, applies it, and offers the full
   skill afterwards.
5. **Compose** — `SKILL.md`, `workflows.md`, `source-index.md`, and `README.md`; two
   independent sources per recommendation, disagreements shown, stale advice flagged.
6. **Validate** — `create-a-skill` validator plus a privacy check.
7. **Install, and optionally publish** — it installs to your skills folder. Publishing to
   a repository happens only if you set `repo=` in `~/.config/learn-from-youtube/config`
   to a clone you own, and only after you say yes.

## What it insists on

1. No audio. Media is never downloaded or played; browser pages are muted first.
2. Transcripts live in a temporary folder outside any repository and are deleted after
   composing. They are never committed or published. Quotes stay under 15 words and are
   attributed; the privacy check fails on longer quotes and on text copied from a
   transcript.
3. Nothing private reaches the public repository: `privacy-check.sh` blocks home paths,
   emails, secrets, private hosts, and your deny-list terms.
4. Every recommendation has two independent sources; every claim has a timestamp.
5. Rate limits are respected; the fetcher gives up cleanly instead of hammering YouTube.

## Requirements

- [`yt-dlp`](https://github.com/yt-dlp/yt-dlp) (`brew install yt-dlp` or `pipx install yt-dlp`)
- Bash and awk. A browser tool is optional, for the fallback.

## Scripts

Read each script before running it.

| Script | What it touches |
|--------|-----------------|
| `scripts/fetch-transcripts.sh` | Calls YouTube through `yt-dlp` for captions and metadata only; writes `sources.tsv` and `failures.log` to the folder you pass, and transcripts to a temporary folder outside any repository |
| `scripts/privacy-check.sh` | Reads a skill folder, the deny-list, and optionally the transcripts; writes nothing |

### Deny-list

Put private terms (project codenames, customers, private repositories) in
`~/.config/learn-from-youtube/denylist.txt`, one per line. The privacy check fails on any
match. Keep this file out of every repository.

## Files

```
learn-from-youtube/
├── SKILL.md                    # the workflow: scope → find → transcribe → learn → compose → validate → publish
├── principles.md               # source quality, staleness, synthesis, copyright, privacy, safety
├── sources.md                  # search commands, ranking table, browser fallback
├── templates/
│   ├── learning.md             # one per video
│   └── source-index.md         # citations, disagreements, staleness, gaps
└── scripts/
    ├── fetch-transcripts.sh
    └── privacy-check.sh
```

## Install

```bash
npx skills add hiteshbandhu/skills-i-use --skill learn-from-youtube
# or
ln -sfn /path/to/skills-i-use/skills/learn-from-youtube ~/.claude/skills/learn-from-youtube
```

## Pair with

- **`create-a-skill`** — validator and reviewer subagents used in Step 6.
- **`ai-engineer-talks`** — a bundle of talk-derived skills built in bulk; this skill is
  the on-demand, single-topic version.

## Publish to your own repository

By default it only installs skills locally. To also keep them in a repository of yours,
create `~/.config/learn-from-youtube/config`:

```ini
repo=/path/to/your/skills-repo
dir=skills/learned
```

It checks that you own the clone, or have write access to it, before writing anything.
It commits to that repository only on your yes, and pushes only on a second yes.

In this repository, learned skills live in the [`learned`](../learned/) bundle, not the
core list.

## License

Part of [skills-i-use](https://github.com/hiteshbandhu/skills-i-use).

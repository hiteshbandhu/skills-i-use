# Principles — learn-from-youtube

Rules the agent follows in every run. Read before Step 2.

---

## Source quality

Score each candidate 0-2 on each axis. Pick the highest totals; break ties on depth.

| Axis | 2 | 1 | 0 |
|------|---|---|---|
| **Speaker credibility** | Maintainer or author of the tool, standards editor, or engineer reporting their own production system | Known practitioner, official vendor channel | Unknown, anonymous, or AI-voiced |
| **Venue** | Conference talk (for example Strange Loop, PGConf, GopherCon, Config, AI Engineer), project's own channel | Established educator or podcast with a technical guest | Generic "tips" channel |
| **Depth** | 20+ minutes on the topic, shows code, data, or failures | 8-20 minutes, some specifics | Under 8 minutes, listicle, "in 100 seconds" |
| **Recency** | Within the staleness threshold below | 1-2x the threshold | Older, and the topic moves fast |

**Reject on sight:** reuploads of someone else's talk (check the channel against the
event), clickbait titles ("X is DEAD", "you're doing it WRONG"), Shorts, reaction videos,
compilations, sponsored reviews, and videos with no captions.

**Independence.** Two sources are independent when they have different speakers from
different organisations. Two talks by one person, or two videos from one company channel,
count once.

**Minimums.** Quick mode: 3 videos, 2 independent. Full mode: 5-8 videos, 3 independent.
If you cannot reach 2 independent usable sources, stop and report.

---

## Staleness

Record each video's upload date. Flag guidance as **possibly stale** when the video is
older than the threshold for its field:

| Field | Threshold |
|-------|-----------|
| AI, LLM tooling, frontend frameworks, browser APIs | 12 months |
| Cloud services, libraries, security practice | 24 months |
| Databases, protocols, design fundamentals, writing, process | 60 months |

Take the date from `upload_date` (in `sources.tsv`), not from the title or channel name:
channels get renamed, so a "2026" channel can host a 2017 talk.

A stale point is not wrong. Keep it, mark it, and check it against current docs or a
newer source when it drives a recommendation.

---

## Synthesis

- **Actionable, not a summary.** Write steps, checklists, decision rules, and thresholds.
  "Use a transaction-level advisory lock when X" beats "Speaker A discussed locks".
- **Two sources per recommendation.** A recommendation in `workflows.md` cites at least 2
  independent sources. One-source points go under **Single-source notes**, labelled.
- **Disagreement is content.** When sources conflict, show both positions with
  citations, then name the context that favours each. Do not average them.
- **Numbers keep units and context.** "p99 dropped from 900 ms to 120 ms after Y
  (src-002 @ 14:05, their 40-node cluster)" — never a bare number.
- **Docs win on facts.** If a talk contradicts the current official docs on an API fact,
  follow the docs and note the talk as outdated.
- **No invention.** Every claim in the composed skill traces to a learning file line, and
  every learning line traces to a timestamp. If you did not read it, do not write it.
- **Name the gap.** List scope questions the videos did not answer.

Citation format, used everywhere: `[src-001 @ 7:51](https://youtu.be/<id>?t=471)`.

---

## Copyright

- Transcripts are working material, not output. `fetch-transcripts.sh` keeps them in
  `${TMPDIR:-/tmp}/learn-from-youtube/<topic-slug>/`, outside any repository, and refuses
  a folder that Git would track. Delete them after Step 5.
- Never commit, publish, paste, or attach a transcript, a caption file, or a long excerpt.
- Write the synthesis in your own words. Quote only when the exact wording matters: under
  15 words, in quotation marks, with speaker and timestamp. At most one quote per source.
- Before deleting transcripts, run `privacy-check.sh -t <transcripts>`: it fails on any
  run of 15 words copied from a transcript.
- Link to the video; do not mirror slides, thumbnails, or audio.

---

## Privacy

Treat any repository a learned skill is published to as **public**. A composed skill must
contain nothing that identifies the user's private work.

**Block (privacy-check FAIL):**
- home-folder paths (`/Users/<name>/`, `/home/<name>/`, `C:\Users\<name>\`);
- email addresses other than `noreply` and `example.com` addresses;
- secrets: API keys, tokens, private keys;
- private network addresses and internal hostnames (`10.x`, `192.168.x`, `*.internal`, `*.corp`);
- any term in the user's deny-list file (project codenames, customer names, private repos),
  and a missing deny-list file;
- transcript or caption files (`.vtt`, `.srt`, `transcripts/`);
- quotations of 15 or more words, and text copied from a transcript.

**Review (privacy-check WARN):** the words "internal", "confidential", "proprietary",
"NDA", "stealth", and "do not share".

**Deny-list.** A plain-text file, one term per line, `#` for comments. The script reads
`$LFY_DENYLIST`, else `~/.config/learn-from-youtube/denylist.txt`. A missing file fails
the check; an empty one passes. Ask the user to add codenames there once; never copy the
deny-list into a repository.

**Context leaks.** When this skill runs mid-task, the task's context (project name, file
paths, customer) must not reach the search query, the learnings, or the composed skill.
Generalise: "a Go service with a Postgres job queue", not the project's name.

---

## Safety

- **No sound.** Never download media, never play a video, never open a page without
  muting and pausing every media element first.
- **Rate limits.** One caption track, sleeps between videos, exponential backoff on 429,
  and a hard retry budget. Give up gracefully and say so.
- **No auto-commit, no auto-push.** Ask before each. The repository is public.
- **No account actions.** Do not sign in to YouTube, like, subscribe, or comment.

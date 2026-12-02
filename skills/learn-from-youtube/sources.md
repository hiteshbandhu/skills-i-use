# Sources — find, rank, and read videos

---

## Search with yt-dlp

Run 2-3 queries that mix the topic with venue or role words. Metadata only; nothing
downloads or plays.

```bash
yt-dlp --flat-playlist --ignore-errors \
  --print "%(id)s | %(channel)s | %(duration_string)s | %(view_count)s | %(title)s" \
  "ytsearch15:postgres advisory locks talk"
```

Query ideas: `"<topic> conference talk"`, `"<topic> <tool> maintainer"`,
`"<topic> in production"`, `"<topic> lessons learned"`, `"<topic> deep dive"`.

`--flat-playlist` does not return upload dates. Get dates for the shortlist only:

```bash
yt-dlp --skip-download --ignore-errors --sleep-requests 1 \
  --print "%(id)s | %(upload_date)s | %(channel)s | %(title)s" <id> <id> ...
```

Or let `fetch-transcripts.sh` record them in `sources.tsv`.

## Search with a web search tool

Search `site:youtube.com <topic> talk` and the conference's own site. Conference pages
often link the official recording, which avoids reuploads.

## Ranking

Score with the rubric in [principles.md](principles.md#source-quality). Write the table
into `scope.md`:

```markdown
| ID | Title | Channel | Date | Len | Cred | Venue | Depth | Recency | Total | Pick? | Why |
```

---

## Transcripts with the script

```bash
bash <skill-dir>/scripts/fetch-transcripts.sh -o "<out>/<topic-slug>" <id> https://youtu.be/<id>
```

| Flag | Default | Meaning |
|------|---------|---------|
| `-o DIR` | required | Topic folder; writes `sources.tsv` and `failures.log` |
| `-t DIR` | `${TMPDIR:-/tmp}/learn-from-youtube/<topic-slug>` | Transcripts; refused if Git would track it |
| `-l LANG` | `en` | One caption language; tries one regional variant (for example `en-US`) if the exact code is missing |
| `-s SECONDS` | `8` | Sleep between videos |
| `-r N` | `3` | Retries on HTTP 429 (waits 30 s, 60 s, 120 s) |

Exit code 0 means every video succeeded; 2 means some failed (see `failures.log`);
1 means a usage error or no `yt-dlp`. A run that hits the retry budget stops the
remaining videos and lists them as skipped, so it never hammers YouTube.

The `.txt` output has one line per caption cue, prefixed `[seconds]`, with the rolling
duplicates of auto-captions removed. Use the seconds directly in `?t=` links.

---

## Browser fallback

Use only when the script fails and a browser tool is available. Never play audio.

1. If the browser tool can mute a tab or the whole browser, do it **before** navigating.
   Prefer a fresh automation browser, where autoplay with sound is blocked by default,
   over the user's everyday profile.
2. Navigate to `https://www.youtube.com/watch?v=<id>` and, **as the very first action**,
   run this in the page, before any click or screenshot:

   ```js
   (() => {
     const hush = (m) => { m.muted = true; m.volume = 0; m.autoplay = false; m.pause(); };
     document.querySelectorAll("video, audio").forEach(hush);
     new MutationObserver(() => document.querySelectorAll("video, audio").forEach(hush))
       .observe(document.documentElement, { childList: true, subtree: true });
     document.querySelectorAll("video, audio").forEach((m) =>
       m.addEventListener("play", () => hush(m)));
     return document.querySelectorAll("video, audio").length;
   })();
   ```

3. Decline cookie banners with the most private option. Do not sign in.
4. Expand the description ("...more"), then click **Show transcript**.
5. Read the segments:

   ```js
   [...document.querySelectorAll("ytd-transcript-segment-renderer")].map((s) =>
     s.querySelector(".segment-timestamp")?.textContent.trim() + " " +
     s.querySelector(".segment-text")?.textContent.trim()).join("\n");
   ```

   YouTube changes these selectors. If the result is empty, read the panel's
   accessibility tree or page text instead.
6. Save the text to `transcripts/<id>.txt` (convert `M:SS` to seconds for links) and close
   the tab.
7. Run the mute script again if the page navigates.

If the transcript panel does not exist, the video has no captions. Record it in
`failures.log` and move on.

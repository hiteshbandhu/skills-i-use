# DESIGN.md template

Copy this into the user's repository (for example `docs/DESIGN.md`) and fill every
section with measured or decided values. Delete guidance lines in italics.

````markdown
# <Product> design system

*One sentence on the feel, in the owner's words.* For example: "Calm and dense. Depth
comes from borders and fill steps."

**Sources.** Type scale and spacing adapted from <site>. Neutral ramp adapted from
<site>. Research notes: <path to NOTES.md, outside the repository>.

## Principles

*3–5 rules that settle arguments.* For example:

1. Colour means something. Accents mark state or action, never decoration.
2. One border colour everywhere: `--border`.
3. Elevation is a border plus a fill step.

## Colour

| Token | Light | Dark | Use | Contrast on `--surface` |
|-------|-------|------|-----|-------------------------|
| `--text` | `#111110` | `#ededec` | Body and headings | 18.9:1 |
| `--text-muted` | `#6f6e69` | `#a1a09a` | Secondary text | 5.1:1 |
| `--surface` | `#ffffff` | `#0f0f0e` | Page | — |
| `--surface-2` | `#f5f5f4` | `#1a1a19` | Tiles, code | — |
| `--border` | `#e7e5e4` | `#2a2a28` | Hairlines | — |
| `--accent` | … | … | Primary action | … |
| `--success`, `--warning`, `--danger` | … | … | State only | … |

## Type

Font: <open font>, replacing <source font>. Mono: <open mono font>.

| Token | Size | Line height | Weight | Tracking | Use |
|-------|------|-------------|--------|----------|-----|
| `--text-display` | `clamp(40px, 6vw, 72px)` | 1.05 | 600 | -0.03em | Hero |
| `--text-h2` | `clamp(28px, 3.5vw, 40px)` | 1.15 | 600 | -0.02em | Section titles |
| `--text-body` | 16px | 1.6 | 400 | 0 | Paragraphs |
| `--text-small` | 14px | 1.5 | 400 | 0 | UI, captions |
| `--text-micro` | 12px | 1.4 | 500 | 0.02em | Labels |

## Space and layout

- Base unit: 4 px. Scale: 4, 8, 12, 16, 24, 32, 48, 64, 96, 128.
- Container: 1200 px max, 24 px side padding (16 px below 640 px).
- Section rhythm: 128 px between sections at 1440 px, 64 px at 390 px.
- Grid: 12 columns, 24 px gutter.

## Shape

- Radii: `--radius-sm` 6 px (inputs, chips), `--radius` 10 px (cards), `--radius-full`
  9999 px (pills).
- Borders: 1 px `--border`. Never 2 px except focus.
- Elevation: *say how depth works, for example "a border and `--surface-2`".*

## Motion

- Durations: 120 ms (hover), 200 ms (open and close), 400 ms (page reveals).
- Easing: `cubic-bezier(0.2, 0, 0, 1)` for enter, `cubic-bezier(0.4, 0, 1, 1)` for exit.
- `prefers-reduced-motion: reduce`: fade only, 0 ms transforms.

## Components

*One block per component: anatomy, sizes, and a state table.*

### Button

| Size | Height | Padding | Font | Radius |
|------|--------|---------|------|--------|
| sm | 32 px | 0 12 px | `--text-small` 500 | `--radius-sm` |
| md | 40 px | 0 16 px | `--text-small` 500 | `--radius-sm` |

| State | Primary | Secondary |
|-------|---------|-----------|
| Default | `--accent` fill, white text | `--surface` fill, `--border` |
| Hover | Accent 8% darker | `--surface-2` fill |
| Active | Accent 12% darker | `--surface-2`, border `--text-muted` |
| Focus-visible | 2 px `--accent` outline, 2 px offset | Same |
| Disabled | 40% opacity, `not-allowed` | Same |
| Loading | Spinner replaces the label, width fixed | Same |

### Input, card, nav, footer, code block, table, …

## Don't

*The specific mistakes this system bans.* For example: no `box-shadow` except focus
rings, no gradients on text, no more than one accent per view, no centred body text
longer than two lines.

## Improvements over the sources

*List each change from [remix-rules.md](remix-rules.md) you made, with the reason.*
For example: "Snapped 13 px and 15 px text to 14 px. Raised muted text from 3.9:1 to
5.1:1. Added dark mode, which <site> lacks."
````

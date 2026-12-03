# Extract: measuring a live site

Numbers come from the rendered page, not from the source files and not from memory.
A stylesheet tells you what a class could do. `getComputedStyle` tells you what the
visitor sees.

## Per-site routine

1. Open the page at 1440 × 900.
2. Scroll to the bottom in steps (for example 600 px every 300 ms), then back to the top.
   Lazy sections, scroll-triggered reveals, and sticky headers settle only after this.
3. Close cookie banners with the most privacy-preserving choice, so they don't skew
   the tallies.
4. Screenshot each `section` (or each viewport-height slice) at 1440 px.
5. Run `scripts/extract-tokens.js` and save the JSON as `tokens-1440.json`.
6. Save the HTML as `page.html`.
7. Repeat steps 1–5 at 390 × 844 and save `tokens-390.json`. Comparing the two shows
   which values are fluid and where the breakpoints sit.

Folder per site:

```
research/<site>/
├── page.html
├── tokens-1440.json
├── tokens-390.json
└── shots/1440-01-hero.png, 1440-02-…, 390-01-hero.png, …
```

## Running the extractor

| Tool | How |
|------|-----|
| Playwright (Node) | `const report = await page.evaluate(fs.readFileSync('extract-tokens.js', 'utf8'))` |
| Agent browser tools | Paste the file contents into the JavaScript-exec call; the last expression is the report |
| DevTools console | Paste the file; right-click the result and copy the object |

A minimal Playwright runner:

```js
import { chromium } from 'playwright';
import fs from 'node:fs';
const [, , script, url, out] = process.argv;
const browser = await chromium.launch();
for (const [w, h] of [[1440, 900], [390, 844]]) {
  const page = await browser.newPage({ viewport: { width: w, height: h } });
  await page.goto(url, { waitUntil: 'networkidle' });
  for (let y = 0; y < await page.evaluate(() => document.body.scrollHeight); y += 600) {
    await page.evaluate((y) => scrollTo(0, y), y);
    await page.waitForTimeout(300);
  }
  await page.evaluate(() => scrollTo(0, 0));
  fs.writeFileSync(`${out}/tokens-${w}.json`,
    JSON.stringify(await page.evaluate(fs.readFileSync(script, 'utf8')), null, 2));
  if (w === 1440) fs.writeFileSync(`${out}/page.html`, await page.content());
  await page.screenshot({ path: `${out}/full-${w}.png`, fullPage: true });
  await page.close();
}
await browser.close();
```

## Reading the report

| Field | What to take from it |
|-------|----------------------|
| `rootVars` | The site's own token names. Names such as `--gray-a8` or `--space-4` show the scale they think in |
| `colors.text` | The top 3–5 are the real text ramp (primary, secondary, tertiary) |
| `colors.borders` | Hairline colour and width. Premium sites often use one border colour everywhere |
| `type.sizes` + `lineHeights` | The type scale. Ignore counts of 1–2; they are one-offs |
| `space.spacing` | The base unit. If 4, 8, 12, 16, 24, 32 dominate, it's a 4 px grid |
| `space.maxWidths` | Container widths |
| `shape.radii` | Radius scale. `9999px` means pill buttons or tags |
| `shape.shadows` | Count and kind. `0 0 0 1px` is a border drawn as a shadow, not elevation |
| `motion` | Durations and easing curves in use |
| `components` | Exact button, input, card, nav, and footer specs |
| `lowContrast` | Pairs below WCAG AA. Don't copy these; fix them in the remix |
| `media` | `canvas`/`video`-heavy heroes can't be reproduced with CSS alone |

**Limits:** contrast uses the nearest solid background, so text over images or
gradients can show as a false positive. Check those by eye. The element scan stops at
6,000 nodes.

## What numbers miss: read the markup

Open `page.html` and the screenshots, and write down:

- **Section structure:** the order of sections and the grid inside each (columns, gutters).
- **Product mockups:** real DOM (inspectable text), images, video, or canvas. Real DOM
  mockups stay sharp and can animate. Note which the site uses.
- **Depth without shadows:** hairline borders, a tinted tile on white, a 1 px inner
  ring, or contrast between fills.
- **Scroll effects:** CSS `animation-timeline`, `IntersectionObserver` reveals, or a
  library (look for GSAP, Framer Motion, or Lenis in the script tags).
- **Detail:** focus rings, selection colour, link underline offset, number styling
  (`font-variant-numeric: tabular-nums`), and the favicon and OG image.

## Spot-checking a curated DESIGN.md

Curated files are written by people and age as sites change. Pick 5–10 values from
the file (body size, primary text colour, border colour, button height and radius,
container width) and compare with `tokens-1440.json`. When they disagree, the live
site wins and you note the difference in `NOTES.md`.

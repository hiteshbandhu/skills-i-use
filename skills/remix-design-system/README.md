# Remix Design System

Lift the design system off sites you admire, then make it yours and better. The skill
measures real pages in a browser (type scale, spacing, radii, borders, component
specs, motion, and how depth works without shadows), writes the findings down with
numbers, and remixes the best one or two sources into an original `DESIGN.md` for
your product. It then applies the system and proves it with measurements, not
eyeballing.

"Better" is a checklist, not a vibe: values snapped to one scale, WCAG AA contrast,
every component state defined, dark mode, reduced motion, fluid type, and no unused
tokens. "Yours" is a rule: craft is borrowed, identity never is. No logos, copy,
images, or unlicensed fonts.

Output: `./skill-outputs/remix-design-system/<project>/` (research notes, token JSON,
screenshots). The final `DESIGN.md` goes in your repository.

## Usage

```
@remix-design-system study linear.app, vercel.com and resend.com and give us a DESIGN.md
@remix-design-system our UI looks generic; reskin it with a proven system
make it look like Stripe's docs but ours
steal a good DESIGN.md for this landing page and apply it
```

## The loop

1. **Scope:** which product, what must stay, 3–6 sites, the feel, and reskin (default)
   or new direction.
2. **Curated first:** check collections such as
   [awesome-design-md](https://github.com/VoltAgent/awesome-design-md) for a written
   system, then spot-check it against the live site.
3. **Measure:** screenshots at 1440 and 390 px, saved HTML, and the token report from
   `scripts/extract-tokens.js`.
4. **Notes:** a value table per site, the patterns that make them feel premium, and
   what each does badly.
5. **Remix:** one or two bases, your brand kept, improvements listed, and a
   `DESIGN.md` with credits.
6. **Apply and prove:** tokens in one place, components to spec, re-run the extractor
   on your own page, and before and after screenshots.

## Files

```
remix-design-system/
├── SKILL.md                # the workflow
├── extract.md              # browser routine, Playwright runner, how to read the report
├── remix-rules.md          # what you can take, choosing a base, what "better" means
├── design-md-template.md   # shape of the final DESIGN.md
└── scripts/
    └── extract-tokens.js   # in-page collector that returns a JSON token report
```

## Script

`scripts/extract-tokens.js` runs inside a web page (Playwright `page.evaluate`, an
agent's JavaScript tool, or the DevTools console). It only reads the DOM and computed
styles and returns an object. It makes no network requests and writes nothing.

## Install

```bash
npx skills add hiteshbandhu/skills-i-use --skill remix-design-system
# or
ln -sfn /path/to/skills-i-use/skills/remix-design-system ~/.claude/skills/remix-design-system
```

Needs a browser the agent can drive: Playwright (`npm i playwright`), the agent's
built-in browser tools, or Chrome DevTools.

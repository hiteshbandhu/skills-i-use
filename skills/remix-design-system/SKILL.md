---
name: remix-design-system
description: >
  Lifts the design system off real websites you admire (measured tokens, type scale,
  spacing, radii, borders, component specs, and how they get depth without shadows),
  then remixes it into a better, original DESIGN.md for your own product and applies it.
  Starts from curated DESIGN.md files when one exists, otherwise measures the live site
  in a browser with getComputedStyle. "Better" is concrete: snap values to a scale, fix
  contrast, fill in missing states, add dark mode and reduced motion. Borrows craft,
  never identity: no logos, licensed fonts, copy, or images. Triggers on "steal the
  design system from X", "copy how Linear/Stripe/Vercel look", "make it look like X but
  ours", "get a good DESIGN.md", "study these sites and give us a design system",
  "our design system looks generic", "reskin this with a proven system".
---

# Remix a design system

Take the craft of sites that already look great, measure it instead of guessing, and
turn it into a design system that is yours and better than any single source.

**Supporting files:**
- [extract.md](extract.md): browser recipes, what to measure, and how to read markup
- [scripts/extract-tokens.js](scripts/extract-tokens.js): paste-in collector that returns a JSON token report
- [design-md-template.md](design-md-template.md): the shape of the final `DESIGN.md`
- [remix-rules.md](remix-rules.md): what "better" means, and what you must never copy

Output: `{SKILL_OUTPUT_DIR}/remix-design-system/<project>/`. See [../OUTPUT.md](../OUTPUT.md).
The final `DESIGN.md` goes in the user's repository (for example `docs/DESIGN.md`).

---

## Step 0: Scope it before you open a browser

Ask, or read from the request:

| Question | Why it matters |
|----------|----------------|
| Which product gets the system, and what is it for? | A dev tool and a consumer app need different density |
| What must stay? | Brand colours, copy, approved layout, logo, mascot |
| Which sites? (3–6) | If none are given, propose 6 that fit the brief and say why |
| What is the feel, in the owner's words? | For example "calm, dense, and mostly monochrome" |
| Reskin or new direction? | **Default to reskin.** Keep the approved layout and change craft only |

The default matters. A study of other sites is for type, spacing, borders, components,
and detail. It is not licence to restructure an approved layout into a source site's
layout. Change structure only when the owner asks for a new direction.

## Step 1: Check for a curated DESIGN.md first

Curated collections document the design systems of well-known sites as Markdown, for
example [VoltAgent/awesome-design-md](https://github.com/VoltAgent/awesome-design-md).

1. Browse the collection by URL and list the files that match the feel.
2. Pick the one or two that fit best. Note what each gets right.
3. Treat curated files as a head start, not the truth: they can be stale. Spot-check
   5–10 values against the live site in Step 2.

## Step 2: Measure the live sites

For each site, in a real browser (Playwright, the agent's browser tools, or a headless
script; see [extract.md](extract.md)):

1. Load at **1440 px** and **390 px**. Scroll the full page so lazy sections render.
2. Take one screenshot per section at each width.
3. Save the HTML (`page.content()` or `document.documentElement.outerHTML`).
4. Run [scripts/extract-tokens.js](scripts/extract-tokens.js) in the page and save its
   JSON. It returns `:root` custom properties, ranked colours, font stacks, the type
   scale, spacing, radii, borders, shadows, container widths, motion, and the computed
   specs of buttons, inputs, cards, nav, and footer.
5. Read the markup for what numbers miss: grid structure, whether product mockups are
   real DOM, images, or video, how scroll effects are built, and how they show depth
   without shadows.

Save everything under `<output>/research/<site>/`. Run sites in parallel subagents
when there are more than three.

## Step 3: Write the findings

Write `<output>/research/NOTES.md`:

- One table of concrete values per site: body size and line height, heading scale,
  base spacing unit, container width, radii, border colour and width, accent count,
  shadow count.
- The 5–10 patterns that make these sites feel premium, each with the value that
  shows it (for example "one 1px border colour on every card, no `box-shadow`").
- What each site does badly. Step 4 fixes these.

## Step 4: Remix into your own system

Follow [remix-rules.md](remix-rules.md). In short:

1. **Choose a base**: one or two sources whose rules fit the brief. Don't average all
   six; an average of good systems is a bland one.
2. **Keep what is yours**: brand colours, copy, layout, and voice from Step 0.
3. **Make it better**, and record each improvement:
   - Snap stray values to one scale (spacing, type, radii).
   - Meet WCAG AA contrast for every text and background pair you define.
   - Define every state: hover, active, focus-visible, disabled, loading, error, empty.
   - Add dark mode tokens and `prefers-reduced-motion` behaviour if the source lacks them.
   - Use fluid type with `clamp()` where the source jumps at breakpoints.
   - Cut tokens the product doesn't need.
4. **Replace what you can't take**: swap licensed fonts for open ones with a similar
   feel, and draw your own icons and illustrations.

Write the result with [design-md-template.md](design-md-template.md) to the user's
repository, with a credit line for each source.

## Step 5: Apply it and prove it

1. Put the tokens in one place (CSS custom properties, a Tailwind theme, or the
   project's existing token file). Components read tokens, never raw values.
2. Update components to the spec, one commit per logical step.
3. Measure, don't eyeball:
   - Run `extract-tokens.js` on your own page and diff it against `DESIGN.md`. Every
     colour, size, and radius must come from the token list.
   - Check rules with search, for example `grep -rn "box-shadow" src` returns only
     focus outlines when the system bans shadows.
   - Screenshot at 1440 and 390 px next to the reference screenshots.
4. Report: the sources used, the `DESIGN.md` path, the list of improvements over the
   sources, and before and after screenshots.

---

## Hard rules

- **Craft, not identity.** Never copy logos, wordmarks, illustrations, photos, copy,
  icon sets, or fonts you have no licence for. See [remix-rules.md](remix-rules.md).
- **Measured values only.** Every number in `DESIGN.md` comes from a measurement or a
  stated decision, never from memory of what a site "probably" uses.
- **Reskin unless told otherwise.** Don't change an approved layout because a source
  site lays things out differently.
- **Credit sources** in `DESIGN.md`.
- **Never commit research dumps** (HTML, screenshots, JSON) into the user's
  repository. They stay in the output folder.

# Remix rules

## What you can take, and what you can't

| Take (craft) | Never take (identity) |
|--------------|-----------------------|
| Type scale, line heights, letter spacing | Logos, wordmarks, and brand marks |
| Spacing unit and rhythm | Illustrations, photos, and 3D renders |
| Radii, border widths, border colours | Marketing copy and headlines |
| Neutral colour ramps | A signature brand colour used as your primary |
| Component proportions (button height, input padding) | Icon sets under a restrictive licence |
| Motion durations and easing curves | Fonts you have no licence for |
| Patterns, such as hairline cards and tabular numbers | A layout so close it reads as a clone |

Design values such as "14 px text, 8 px radius, 1 px border" are common practice and
free to use. The combination that makes a brand recognisable is not. If someone would
look at your page and name the source site, you copied identity: change it.

**Fonts.** Many premium sites use licensed faces (for example Söhne or a custom
grotesk). Replace each with an open font of a similar feel, such as Inter, Geist,
IBM Plex, Manrope, or Instrument Sans, and retune size and tracking, since metrics
differ between faces.

**Credit.** Name each source at the top of `DESIGN.md`: "Type scale and spacing
adapted from <site>; neutral ramp adapted from <site>."

## Choosing the base

1. Score each site against the feel from Step 0, out of 5.
2. Take the best one as the base for type and spacing.
3. Optionally take a second site for one area where it is clearly stronger, for
   example its form controls or its code blocks.
4. Never blend more than two. Averaged systems lose the decisions that made each
   source good.

## What "better" means

Each improvement is checkable. List the ones you made in the `DESIGN.md` changelog.

| Improvement | Check |
|-------------|-------|
| **One scale per dimension.** Snap stray values (7 px, 13 px, 18 px) to the scale | Every value in the token list belongs to a named step |
| **Contrast.** Every defined text and background pair meets WCAG AA: 4.5:1 for body text, 3:1 for large text and UI borders that carry meaning | Ratios listed in the colour table |
| **All states.** Default, hover, active, focus-visible, disabled, loading, error, and empty, for every interactive component | State table per component |
| **Focus.** A visible outline, for example `2px solid` with a `2px` offset, never removed | Tab through the page |
| **Dark mode.** Semantic tokens (`--text`, `--surface`, `--border`) with light and dark values | Toggle `prefers-color-scheme` |
| **Reduced motion.** Every animation has a `prefers-reduced-motion: reduce` fallback | Emulate the media query |
| **Fluid type.** Use `clamp()` for display sizes instead of jumps at breakpoints | Compare at 390, 768, and 1440 px |
| **Tabular numbers** for prices, stats, and tables | `font-variant-numeric: tabular-nums` |
| **Fewer tokens.** Remove anything the product won't use | Every token is used at least once |
| **Semantic colour.** Colour carries meaning (success, warning, danger, info), not decoration | Each accent has one documented job |

## Keep what is yours

The remix never overrides these unless the owner says so:

- brand colours, used as accents on the borrowed neutrals;
- the approved layout and section order;
- copy and voice;
- logo, mascot, and illustrations;
- any explicit rule from the owner, for example "no gradients".

When a source rule conflicts with an owner rule, the owner rule wins and `DESIGN.md`
says so.

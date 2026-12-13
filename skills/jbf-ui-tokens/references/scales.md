# Building scales

Each scale is a short, evenly stepped set of values. Fewer steps means fewer near-misses for agents to choose between.

## Color

Build ramps in **OKLCH**, where equal steps in lightness look equal and hue stays steady.

- **Brand ramps:** for each brand hue from the palette, make about 10 steps (50, 100…900, 950). Keep the hue fixed, step lightness from about 97% down to about 20%, and let chroma peak in the middle steps and fall off at both ends. Put the palette's exact color at the step whose lightness is closest, and build the rest around it.
- **Neutrals:** a ramp with a small amount of chroma (about 0.005–0.02) toward the brand hue, so grays belong to the palette. Pure zero-chroma gray is a choice, not a default.
- **Status hues:** one ramp each for success, warning, danger and info. Pick hues that sit apart from the brand accent, so a red brand still has a distinguishable danger.
- **Gamut:** high-chroma OKLCH values can sit outside sRGB. Check that each value displays as intended, and lower chroma where it clips.
- **Dark themes** reuse the same ramps from the other end: surfaces from the 900–950 steps, text from the 50–200 steps. Accents usually move one or two steps lighter to keep contrast on dark surfaces.

## Space

One base unit, usually 4px (0.25rem). Steps: 0, 1, 2, 3, 4, 5, 6, 8, 10, 12, 16, 20, 24 times the base. Use rem so spacing follows the user's font size.

## Type

- A ratio between steps: about 1.125–1.2 for dense app UI, about 1.25–1.333 for marketing and reading surfaces.
- Steps from caption to display: usually xs, sm, base, lg, xl, 2xl, 3xl, 4xl, plus display sizes on Persuade surfaces. Body is `base` at 1rem or larger.
- Each size step carries its line height: about 1.5 for body, tightening to about 1.1 for display.
- Weights: only those the fonts actually ship, and only those the design uses (often three).
- Letter spacing: slightly negative on large display sizes, slightly positive on small caps or uppercase labels.
- Font family tokens: `font-body`, `font-display` and `font-mono`, each with a fallback stack.
- Fluid sizes with `clamp()` for display steps on Persuade surfaces; fixed steps for app UI.

## Radius

Three or four steps plus `full`: for example `sm` (inputs, small controls), `md` (buttons, cards), `lg` (dialogs, large containers). A square look is `0` across the board; set it deliberately.

## Elevation

Three to five levels, each a shadow that matches its theme. Light themes use soft, low-opacity shadows; dark themes need stronger, darker shadows, or a lighter surface step, to read as raised. Make elevation a role (`elevation-raised`, `elevation-overlay`) so each theme can answer it differently.

## Motion

- Durations: `fast` (about 100–150ms, hover and press), `base` (about 200–250ms, small transitions), `slow` (about 300–400ms, entering panels and dialogs).
- Easings: an `ease-out` curve for elements entering, an `ease-in` curve for elements leaving, and one standard curve for state changes.
- Reduced motion: point the duration tokens at near-zero values under `prefers-reduced-motion: reduce` (see `theming.md`).
- How motion uses these tokens (purpose, choreography, view transitions) belongs to the `jbf-ui-motion` skill.

## Z-index

Named layers, not numbers chosen per component: `base`, `raised`, `dropdown`, `sticky`, `overlay`, `modal`, `popover`, `toast`, `tooltip`. Space them apart (by 10 or 100) so a new layer can fit between two.

## Breakpoints and widths

Breakpoints come from where the layout breaks, not from device names. Add content widths (`measure` for reading columns, `container` for page width) as tokens when the layout uses them.

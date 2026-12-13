# Checks

Run every check and record its result. A failing check gets fixed and rerun; the run is finished when all of them pass.

## 1. References resolve

Every `var(--name)` in the token file and the touched files names a token that exists. No token points back at itself through a chain. How: list every defined custom property and every `var()` use with a regex search, and compare the two lists. In the browser, a computed value of `""` for a custom property means it failed to resolve.

## 2. Hardcoded and stock values are gone

Rerun the searches in `retrofit.md` over the touched files. Real hits left: zero. Report the count before and after.

## 3. Contrast in every theme

Build the matrix: every foreground role against every surface it is allowed to sit on, in every theme. At minimum:

- `fg`, `fg-muted` and `fg-faint` on each surface role
- each `on-*` role on its fill (`on-accent` on `accent`, `on-danger` on `danger`)
- `accent` used as link text on each surface
- `border-strong` and `focus-ring` against the surfaces they sit next to

Compute each ratio from the resolved color values: in the browser, read the computed colors and apply the WCAG contrast formula; without a browser, convert each value to sRGB and compute by hand. Thresholds:

| Pair | Minimum |
|---|---|
| Body and UI text | 4.5:1 |
| Large text (24px and up, or 18.66px bold and up) | 3:1 |
| Borders of inputs, focus rings, icons that carry meaning | 3:1 |
| Placeholder text | 4.5:1, like any other text |
| Disabled controls | Exempt, but report it |

Report the matrix as a table per theme. Any failing pair gets a different primitive, then the whole matrix for that theme is rerun.

## 4. The build passes

Run the project's build or type check, and its dev server. Watch for unknown-utility errors from Tailwind: they mean a class still names a value that the cleared namespaces removed.

## 5. Unused tokens

List tokens defined but never used outside the token file. Remove them, or keep them only when they are part of a complete scale.

## 6. Renders

Capture the screens named in step 7 of `SKILL.md` into `.design-review/`. Open each capture and confirm:

- every theme looks finished: no white flash of an unthemed surface, no stock-blue focus rings, no unreadable text
- native controls (scrollbars, selects, date inputs) match each theme
- after a Retrofit, the before and after captures match apart from the listed snaps
- after an Extract, the differences from the source captures are listed

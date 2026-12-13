# Fluid sizes and the mobile viewport

## clamp()

`clamp(min, preferred, max)` scales a size between two limits.

```css
h1 { font-size: clamp(2rem, 1.25rem + 3vw, 3.5rem); }
.section { padding-block: clamp(var(--space-8), 6vw, var(--space-16)); }
```

- The preferred value always mixes a `rem` term with a `vw` (or `cqi`) term. A size in `vw` alone ignores browser zoom, which fails WCAG's resize-text requirement.
- Work out the preferred value from the two end points, with sizes and widths in the same unit (rem): for a size going from `minSize` at `minWidth` to `maxSize` at `maxWidth`, the slope is `(maxSize − minSize) / (maxWidth − minWidth)`, the `vw` term is `slope × 100`, and the `rem` term is `minSize − slope × minWidth`.
- Use fluid type for display and heading steps on Persuade surfaces. Body text and app UI stay on fixed steps; the `design-tokens` scales decide which.

## min() and max()

- `inline-size: min(100%, 40rem)`: full width up to a cap, without a media query.
- `padding-inline: max(var(--space-4), env(safe-area-inset-left))`: at least the token, more where the device needs it.

## Viewport height

`100vh` on mobile is the height with the browser's toolbars hidden, so content set to `100vh` hides behind them.

| Unit | Height used | Use for |
|---|---|---|
| `dvh` | The current visible height; changes as toolbars show and hide | Full-height app shells, `min-height` |
| `svh` | The height with toolbars shown (smallest) | Heroes and anything that must fit without scrolling |
| `lvh` | The height with toolbars hidden (largest) | Backgrounds that must cover during scroll |

- Prefer `min-height` over `height`, so content longer than the screen still grows.
- `dvh` changes while the user scrolls. Avoid it on elements whose resize would shift content below them; use `svh` there.
- Supported in all current browsers. For older ones, write the `vh` line first and the new unit second.

## Safe areas

Phones with notches and home indicators cut into the edges.

- Add `viewport-fit=cover` to the viewport meta tag only when the design draws to the edges.
- Then pad edge-attached UI with `env(safe-area-inset-top)` and the other three sides, for example a bottom bar with `padding-bottom: max(var(--space-2), env(safe-area-inset-bottom))`.

## The viewport meta tag

```html
<meta name="viewport" content="width=device-width, initial-scale=1">
```

Never add `maximum-scale=1` or `user-scalable=no`; they block zoom. Next.js adds this tag itself; change it through the `viewport` export.

## Form zoom on iOS

iOS Safari zooms the page when a focused input's font size is below 16px. Keep input text at `1rem` or more on touch devices rather than locking zoom.

## Logical properties

| Physical | Logical |
|---|---|
| `margin-left`, `margin-right` | `margin-inline-start`, `margin-inline-end` (or `margin-inline`) |
| `padding-top`, `padding-bottom` | `padding-block` |
| `width`, `height` | `inline-size`, `block-size` |
| `left`, `right` | `inset-inline-start`, `inset-inline-end` |
| `text-align: left` | `text-align: start` |

Tailwind: `ms-*`, `me-*`, `ps-*`, `pe-*`, `start-*`, `end-*`, and `text-start`.

## Input-capability queries

Size doesn't tell you the device. Query the input instead:

- `@media (hover: hover)` around hover-only effects, so touch screens don't get stuck hover states.
- `@media (pointer: coarse)` to enlarge targets and spacing for touch.

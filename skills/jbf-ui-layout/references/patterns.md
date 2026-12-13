# Layout patterns

Reach for an intrinsic pattern first: it adapts to any width without a breakpoint. Each pattern below names the shape, the CSS, and the Tailwind equivalent where one is short.

## Stack

Vertical rhythm between siblings. Use `gap`, never margins on children.

```css
.stack { display: flex; flex-direction: column; gap: var(--space-4); }
```

Tailwind: `flex flex-col gap-4`.

## Cluster

Items in a row that wrap as a group: tags, buttons, metadata.

```css
.cluster { display: flex; flex-wrap: wrap; gap: var(--space-2); align-items: center; }
```

## Auto grid

Cards and tiles. The column count falls out of the width.

```css
.grid {
  display: grid;
  gap: var(--space-4);
  grid-template-columns: repeat(auto-fill, minmax(min(16rem, 100%), 1fr));
}
```

- `min(16rem, 100%)` keeps a single column from overflowing on screens narrower than 16rem.
- `auto-fill` keeps empty tracks, so a short last row keeps card widths. `auto-fit` collapses them, so few items stretch to fill the row. Pick by what a short list should look like.

Tailwind: `grid gap-4 grid-cols-[repeat(auto-fill,minmax(min(16rem,100%),1fr))]`.

## Sidebar

A fixed-ish side panel beside fluid content, which stacks when the content would get too narrow.

```css
.with-sidebar { display: flex; flex-wrap: wrap; gap: var(--space-6); }
.with-sidebar > .side { flex: 1 1 15rem; }
.with-sidebar > .main { flex: 999 1 0; min-width: min(30rem, 100%); }
```

The main column takes almost all spare space; when it would drop below its minimum, it wraps under the side panel.

## Switcher

A row of equal items that becomes a column all at once below a threshold, instead of leaving one item orphaned.

```css
.switcher { display: flex; flex-wrap: wrap; gap: var(--space-4); }
.switcher > * { flex-grow: 1; flex-basis: calc((40rem - 100%) * 999); }
```

Above 40rem of container width the basis is negative (treated as 0), so items share the row; below it the basis is huge, so each takes a full line.

## Page shell

Header, optional sidebars, main, footer. This is where media queries belong.

```css
.shell {
  display: grid;
  min-height: 100dvh;
  grid-template: "header" auto "nav" auto "main" 1fr "footer" auto / 1fr;
}
@media (min-width: 64rem) {
  .shell { grid-template: "header header" auto "nav main" 1fr "footer footer" auto / 16rem 1fr; }
}
.shell > header { grid-area: header; }
.shell > nav    { grid-area: nav; }
.shell > main   { grid-area: main; }
.shell > footer { grid-area: footer; }
```

Content width: cap reading text at about 65–75 characters (`max-inline-size: 70ch`, or the `measure` token) and center the page with `margin-inline: auto` and the `container` width token.

## Navigation

- **Few items (up to about five):** keep them visible and let them wrap, or scroll horizontally with the scroll edge visible.
- **More items:** collapse behind a menu button below the shell breakpoint. The button is a real `button` with `aria-expanded` and `aria-controls`; the panel is a dialog or disclosure built through the `jbf-ui-components` skill.
- **App navigation on phones:** a bottom bar for the 3–5 primary destinations, with a safe-area inset (see `fluid.md`).

## Tables

A table with many columns can't shrink. Choose one, by what the user does with it:

- **Compare across rows:** keep the table; wrap it in a container with `overflow-x: auto`, a visible edge or shadow showing there's more, and a sticky first column for the row label.
- **Read one record at a time:** below a container width, render each row as a card of label/value pairs. Keep the `table` semantics on wide screens.
- **Too many columns everywhere:** let the user choose columns, or move secondary ones to a row detail.

## Forms

- One column on narrow screens; two columns only for fields that belong together (first and last name, city and postcode).
- Labels above fields. Inputs fill their column (`inline-size: 100%`), with a `max-inline-size` for short values like postcodes.
- Action buttons full width on narrow screens, natural width on wide ones.

## Media

- Images: `max-inline-size: 100%; block-size: auto;`, `width` and `height` attributes to reserve space, and `aspect-ratio` with `object-fit: cover` for crops.
- Serve sizes with `srcset` and `sizes`, or the framework's image component (`next/image`) with an accurate `sizes`.
- Use `<picture>` only when the crop or the image itself changes with width (art direction).
- Video and embeds: a wrapper with `aspect-ratio: 16 / 9` and the iframe at 100% of it.

## Long content

- `overflow-wrap: anywhere` on user content, URLs and IDs.
- `min-width: 0` on flex and grid children that hold text, so they can shrink below their content's width.
- Code blocks and pre-formatted text scroll on their own axis.

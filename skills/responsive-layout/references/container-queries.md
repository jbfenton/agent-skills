# Container queries

A component that lives in containers of different widths should lay itself out from its container, not the viewport. The same card can sit in a three-column grid, a sidebar and a modal on one screen.

Supported in all current browsers (size queries since early 2023). Style queries on custom properties are newer; treat them as an enhancement.

## When to use one

- **Yes:** cards, list items, widgets and media objects that appear in more than one layout.
- **No:** the page shell, and anything that only ever has one parent. A media query is simpler there.
- **No:** layouts an intrinsic pattern already handles (`patterns.md`). A container query is the second choice, not the first.

## Setting the container

The parent declares itself a container. The component queries its nearest container ancestor.

```css
.card-slot { container-type: inline-size; }
.sidebar   { container: sidebar / inline-size; }  /* named */
```

- Use `inline-size`. `size` also contains the height, which collapses a container whose height comes from its content.
- A container can't query itself. Put the container on the wrapper, and the queried styles on its children. When a component must be self-contained, give it an outer wrapper element that is the container.
- Containment means the container's width can't depend on its children. In a flex row or `fit-content` parent, give the container an explicit size or `flex: 1`, or it may shrink to zero.

## Queries

```css
.card { display: grid; gap: var(--space-3); }

@container (min-width: 22rem) {
  .card { grid-template-columns: 8rem 1fr; }
}

@container sidebar (max-width: 18rem) {
  .card .meta { display: none; }
}
```

Name a container when components nest inside other containers and must skip past the nearest one.

## Units

`cqi` is 1% of the container's inline size (`cqw`, `cqh`, `cqmin` and `cqmax` also exist). Use them inside `clamp()` for type and space that scale with the component:

```css
.card h3 { font-size: clamp(1rem, 0.8rem + 2cqi, 1.5rem); }
```

Keep a `rem` term in any `clamp()` for text, so browser zoom still scales it.

## Tailwind

Tailwind v4 has container queries built in. Tailwind v3 needs the `@tailwindcss/container-queries` plugin; check `package.json` before using them.

```html
<div class="@container">
  <article class="grid gap-3 @sm:grid-cols-[8rem_1fr]">...</article>
</div>
```

- `@container` marks the container; `@sm:`, `@md:` and so on are container breakpoints, which are separate from the screen breakpoints.
- Named: `@container/sidebar` on the parent, `@sm/sidebar:` on the child.
- Arbitrary sizes: `@min-[22rem]:`.

## Fallback

Only needed when the project supports browsers older than 2023. Write the narrow layout as the base, which is what those browsers get, and put the wider layouts inside `@container`. Use `@supports (container-type: inline-size)` only when the fallback needs its own rules.

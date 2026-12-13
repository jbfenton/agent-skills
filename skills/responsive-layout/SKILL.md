---
name: responsive-layout
description: Builds and fixes layouts that hold at every width, choosing intrinsic layout, container queries or media queries for each region, then proves it with a width sweep from 320px to 1920px. Use when building a page or component layout, when something breaks, overflows or scrolls sideways on mobile or at an in-between width, when a component must fit containers of different sizes, or when adding breakpoints.
---

# Responsive layout

A layout is a set of **reflow rules**: for each region, what it does when space runs out. Write the rules first, build them with as few breakpoints as the content allows, then prove them by sweeping every width, not two.

**The project wins.** Use its breakpoints, width tokens, layout primitives and CSS approach. A breakpoint is added only where content breaks, and then as a token through the `design-tokens` skill.

## 1. Find what's already true

Look before building:

- the breakpoint and width tokens: the Tokens section of `DESIGN.md`, the token file, or Tailwind's theme (`@theme` or `tailwind.config`)
- the layout primitives the project already has: a `Stack`, `Grid`, `Container` or `Sidebar` component, or utility classes for them
- whether container queries are in use (`@container`, `container-type`), and the browsers the project supports
- the page shell: header, navigation, sidebars, footers, and which of them persist across routes

Then classify the request:

- **Build:** a new page, section or component layout. Run every step.
- **Fix:** something breaks at a width. Reproduce it in step 5's sweep first and record the widths where it fails, then map only the broken regions in step 2.
- **Audit:** check an existing surface. Go straight to step 5, then fix what it finds through steps 2–4.

This step is done when the breakpoints in use are listed, with their source.

## 2. Map the regions

Write a table with one row per region of the surface:

| Region | Priority | As space shrinks | Mechanism |
|---|---|---|---|
| Filters sidebar | 2 | Collapses behind a "Filters" button below the shell breakpoint | Media query |
| Product card | 1 | Image above text when the card is narrower than ~22rem | Container query |
| Card grid | 1 | Fewer columns, never below 16rem each | Intrinsic (`auto-fill`) |

The choices for "as space shrinks": stack, wrap, collapse behind a disclosure, scroll on its own axis, truncate with the full value reachable, or hide (only for content that is truly secondary, and never controls the user needs).

Every region needs a rule. A region with none is where the layout will break.

## 3. Choose the mechanism

For each row, pick the first that works:

1. **Intrinsic:** the layout adapts without any breakpoint: grid `auto-fill` or `auto-fit` with `minmax()`, flex wrap, `clamp()` and `min()` sizes. Read `references/patterns.md`.
2. **Container query:** a component that appears in containers of different widths (a card in a grid, a sidebar and a modal). It reads its container, not the screen. Read `references/container-queries.md`.
3. **Media query:** the page shell, and changes that depend on the device rather than the space, such as hover capability or a coarse pointer.

## 4. Build

- Mobile-first: the base styles are the narrow layout; queries add space-using rules as width grows.
- Logical properties (`margin-inline`, `padding-block`, `inset-inline-start`) so the layout survives right-to-left languages.
- Sizes from the token scales; fluid sizes with `clamp()` only where `DESIGN.md` calls for them.
- Viewport heights, safe areas and form zoom follow `references/fluid.md`.
- Every control at least 24×24px with spacing, and primary touch controls 44×44px.

## 5. Check

Follow `references/checks.md`:

- sweep from 320px to 1920px and record every width where the layout changes or breaks
- capture 390px, 1440px, and each change width into `.design-review/layout/`
- check 200% zoom, a landscape phone, touch targets, and long and translated content

If no browser tool is available, stop and tell the user the layout can't be checked yet. Ask whether to enable a browser tool or finish unverified. Tell the user to add `.design-review/` to `.gitignore`.

Fix what fails and sweep again. Stop when the sweep is clean, or after two fix rounds; then list what is still failing.

## Done

The final reply is the evidence. It contains:

- the branch (Build, Fix or Audit) and the breakpoints found in step 1
- the region table from step 2
- any breakpoint or width token added, and why the content needed it
- the sweep result: the widths where the layout changes, and confirmation that no width overflows
- the capture paths, and the zoom, landscape, touch-target and long-content results

A run without the sweep isn't finished.

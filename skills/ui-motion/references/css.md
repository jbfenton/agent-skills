# Motion in CSS

CSS handles most UI motion: state changes, entrances, exits, and scroll-linked effects. It runs off the main thread for `transform` and `opacity`, and transitions retarget on their own when interrupted.

The examples use `--duration-*` and `--ease-*` names; use the project's own motion token names.

## What to animate

- **Cheap:** `transform` (translate, scale, rotate) and `opacity`. These are composited and stay smooth under load.
- **Fine when used sparingly:** `filter`, `clip-path`, `mask`, `background-color`, `color`.
- **Avoid per frame:** `width`, `height`, `top`, `left`, `margin`, `padding`, `box-shadow`. They cause layout or paint on every frame. Instead, scale a wrapper, animate a pseudo-element's opacity for a shadow change, or use a `grid-template-rows: 0fr → 1fr` transition for height.
- `will-change: transform` only on an element about to animate, and removed afterwards. On many elements at once it costs memory.

## Transitions for state

```css
.button {
  transition:
    background-color var(--duration-fast) var(--ease-standard),
    transform var(--duration-fast) var(--ease-standard);
}
.button:active { transform: scale(0.97); }
```

- List the properties. `transition: all` animates things that weren't meant to move, such as a color theme change.
- Transitions interrupt cleanly: a hover that ends mid-way reverses from where it is. Prefer them over keyframes for anything the user can toggle.
- Wrap hover effects in `@media (hover: hover)`.

## Entrances with @starting-style

An element that appears (`display: none` to visible, a newly inserted node, an opened `dialog` or `popover`) has no "before" state to transition from. `@starting-style` provides it:

```css
.toast {
  transition:
    opacity var(--duration-base) var(--ease-out),
    translate var(--duration-base) var(--ease-out);
  @starting-style { opacity: 0; translate: 0 0.5rem; }
}
```

For exits from `display: none` and the top layer, add `display` and `overlay` with `allow-discrete`:

```css
dialog {
  transition:
    opacity var(--duration-base) var(--ease-out),
    scale var(--duration-base) var(--ease-out),
    display var(--duration-base) allow-discrete,
    overlay var(--duration-base) allow-discrete;
  opacity: 0; scale: 0.96;
}
dialog[open] {
  opacity: 1; scale: 1;
  @starting-style { opacity: 0; scale: 0.96; }
}
```

Supported in all current browsers since 2024. In older ones the element appears without animating, which is an acceptable fallback.

For React components that unmount, the node is gone before an exit can play. Use a view transition (`view-transitions.md`), the project's library, or keep the node mounted with a closed state.

## Height: expand and collapse

```css
.collapse { display: grid; grid-template-rows: 0fr; transition: grid-template-rows var(--duration-base) var(--ease-standard); }
.collapse[data-open] { grid-template-rows: 1fr; }
.collapse > * { overflow: hidden; }
```

Native `<details>` can animate with `interpolate-size: allow-keywords` and `::details-content`, where supported; without support it opens instantly.

## Keyframes

Use keyframes for motion with no on/off pair: spinners, a one-off shake, a pulse that runs a fixed number of times.

```css
@keyframes shake { 25% { translate: -4px 0; } 75% { translate: 4px 0; } }
.field[aria-invalid="true"] { animation: shake var(--duration-base) var(--ease-standard) 1; }
```

Keyframes restart rather than retarget when triggered again, so keep them short.

## Hidden until animated

Content that starts hidden and waits for JavaScript to reveal it stays hidden when the script is late, fails, or the element is never observed. Write the visible state as the default and animate *from* hidden with `@starting-style`, keyframes with `animation-fill-mode: backwards`, or a class added by script that only applies when the script runs (`.js .reveal`).

## Scroll-driven animations

CSS can tie an animation to scroll position without JavaScript:

```css
@supports (animation-timeline: view()) {
  @media (prefers-reduced-motion: no-preference) {
    .reveal {
      animation: fade-up linear both;
      animation-timeline: view();
      animation-range: entry 0% entry 40%;
    }
  }
}
@keyframes fade-up { from { opacity: 0; translate: 0 1rem; } }
```

- `scroll()` follows a scroll container's progress (a reading progress bar); `view()` follows an element crossing the viewport.
- Supported in Chromium and recent Safari; check Firefox's current status. Always wrap in `@supports`, so other browsers show the content without animation.
- Scroll effects pass the purpose rule like everything else. A reading progress bar orients; every section fading up is decoration (see `purpose.md`).
- For scroll-triggered (not scroll-linked) effects without CSS support, an `IntersectionObserver` adding a class is enough. Never listen to `scroll` events to animate.
- Prefer `scroll-snap` over script for carousels and paged sections.

## Reduced motion in CSS

When the duration tokens already go near-zero under reduced motion (the `design-tokens` block), most transitions need nothing more. For movement that should become a fade instead:

```css
@media (prefers-reduced-motion: reduce) {
  .toast { @starting-style { translate: none; } }   /* still fades in, no longer slides */
}
```

Change only the starting or in-between position. An element whose closed state is hidden by moving it off-screen must keep that position, or it shows while closed.

Gate large movement (parallax, scroll-linked motion, auto-playing loops) with `@media (prefers-reduced-motion: no-preference)` so it only exists for users who haven't asked to reduce motion.

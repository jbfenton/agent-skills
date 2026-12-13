# Animation libraries

CSS and view transitions cover most UI motion. A library earns its place for springs that keep a gesture's velocity, drag and swipe, animating layout changes of elements that stay mounted, exit animations of unmounting React components, and long timelines.

## Choosing

- **The project already has one:** use it, in the project's existing style, for the rows step 3 sent to a library. Don't mix in a second one.
- **None, and a row needs one:** ask the user before adding a dependency. Suggest Motion for React apps and GSAP for complex timelines or non-React sites. If they decline, use CSS or a view transition and say what the row loses.

## Motion (`motion`, formerly `framer-motion`)

Check the import: `motion/react` is the current package; `framer-motion` is the older name with the same API.

- **Durations and easings:** pass the token values. Read them once from CSS (`getComputedStyle(document.documentElement).getPropertyValue('--duration-base')`) or mirror the tokens in a small TypeScript module generated or kept beside the token file.
- **Exits:** wrap conditionally rendered elements in `<AnimatePresence>`, give each child a stable `key`, and put the exit on the child.
- **Layout animation:** the `layout` prop animates position and size changes with transforms. Add `layoutId` for an element that moves between two components, such as a tab indicator.
- **Springs:** `type: 'spring'` with `bounce` around 0–0.2 for UI; higher only on playful surfaces.
- **Gestures:** `whileTap`, `whileHover`, and `drag` with constraints.
- **Reduced motion:** wrap the app in `<MotionConfig reducedMotion="user">`, which turns transform animations off while keeping opacity. Check for it before building, and add it if it's missing.
- **Server Components:** components that animate are client components. Put the motion in the smallest leaf, not at the top of the route.
- **Bundle:** import `m` with `LazyMotion` and `domAnimation` when bundle size matters, instead of the full `motion` component.

## GSAP

- Create animations inside `useGSAP()` (from `@gsap/react`) or an effect with a cleanup, so they're reverted on unmount.
- Use timelines for sequences, not chained delays.
- `ScrollTrigger` for scroll-driven sequences that CSS can't express; respect reduced motion with `gsap.matchMedia()`.
- Register plugins once, at the app's entry.

## Web Animations API

For one-off scripted animations without a library:

```js
el.animate(
  [{ opacity: 0, transform: 'translateY(8px)' }, { opacity: 1, transform: 'none' }],
  { duration: 200, easing: 'cubic-bezier(0.2, 0, 0, 1)', fill: 'backwards' },
);
```

It returns an `Animation` you can reverse, cancel or await (`animation.finished`). Check `matchMedia('(prefers-reduced-motion: reduce)').matches` before running movement.

## Whatever the tool

The rules in the skill still hold: transform and opacity, token durations, interruptible, content visible without the animation, reduced motion handled, and focus placed where the user expects it.

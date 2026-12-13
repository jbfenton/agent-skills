# View transitions

A view transition snapshots the page before and after a change, then animates between the two snapshots. It gives route changes, shared elements and list reorders smooth motion with little code. Browsers without support apply the change instantly, which is the fallback.

Browser support: Chromium 125+ and recent Safari and Firefox for same-document transitions. Check the installed docs for anything version-sensitive: the React and Next.js docs in `node_modules` win over this file.

Pick the section for the project:

- **React 19.3+ or the Next.js App Router:** React's `<ViewTransition>`.
- **Anything else:** the browser API, `document.startViewTransition()`, or cross-document transitions for multi-page sites.

## React `<ViewTransition>`

```tsx
import { ViewTransition, addTransitionType, startTransition } from 'react';
```

Stable since React 19.3. The Next.js App Router supports it with no config flag; don't add `experimental.viewTransition` or install a canary React.

### What activates it

Only updates inside a Transition: `startTransition`, `useDeferredValue`, or a Suspense boundary revealing content. In Next.js, `<Link>`, `router.push()` and `router.replace()` are Transitions. A plain `setState` changes instantly, and a `flushSync` cancels the animation.

A `<ViewTransition>` only activates when it comes before any DOM node in its component, wrapping the elements it animates.

### Triggers and props

| Prop | Fires when |
|---|---|
| `enter` | The boundary mounts during a Transition |
| `exit` | The boundary unmounts during a Transition |
| `update` | Something inside it changes |
| `share` | A boundary with the same `name` unmounts in one place and mounts in another |
| `default` | Any trigger not set explicitly |

Each takes `"auto"` (the browser's cross-fade), `"none"`, a class name, or an object keyed by transition type with a `default` key. Start from `default="none"`, then name each trigger the boundary should animate; a bare `<ViewTransition>` cross-fades on every Transition, and in Next.js every navigation is one.

### Styling

The class name becomes a `view-transition-class`. Style it through the pseudo-elements:

```css
::view-transition-old(.slide-forward) { animation: var(--duration-slow) var(--ease-in) both slide-out-start; }
::view-transition-new(.slide-forward) { animation: var(--duration-slow) var(--ease-out) both slide-in-end; }
```

`::view-transition-group(...)` animates the size and position between snapshots; `-old` and `-new` are the two images.

### Patterns, in order of value

1. **Shared element:** a thumbnail on a list page becomes the hero image on the detail page. Wrap both in `<ViewTransition name={`photo-${id}`} share="...">`. Names must be unique among mounted boundaries; build them from the item's ID. The destination must be rendered when the navigation commits: keep it above any Suspense boundary, or prefetch and cache its data (`<Link prefetch={true}>` in Next.js).
2. **Suspense reveal:** wrap the fallback in a boundary with an `exit` and the content in one with an `enter` and `default="none"`. Use plain string props here: Suspense reveals happen in their own Transition, with no types. Render anything that appears in both the skeleton and the content (a heading) outside the boundary, or it flickers.
3. **List identity:** give each item a `key` and its own `<ViewTransition>`, and filters, sorts and reorders animate each item to its new place. Use committed state for the order; `useOptimistic` values resolve before the snapshot and don't animate.
4. **Enter and exit:** a panel or row mounting or unmounting during a Transition. Always pair `enter` with `exit`, or the old content vanishes while the new animates.
5. **Route changes:** directional slides only for hierarchy (list to detail and back) and ordered sequences (previous and next). Sibling routes (tabs) cross-fade or don't animate.

### Directional navigation

Tag the Transition with a type, then map types to classes on each page's boundary:

```tsx
<ViewTransition
  enter={{ 'nav-forward': 'slide-forward', 'nav-back': 'slide-back', default: 'none' }}
  exit={{ 'nav-forward': 'slide-forward', 'nav-back': 'slide-back', default: 'none' }}
  default="none"
>
  {page}
</ViewTransition>
```

- Next.js 16.2+: `<Link href="/items/1" transitionTypes={['nav-forward']}>`, which works in Server Components. Check with `grep -r transitionTypes node_modules/next/dist` on older versions.
- Elsewhere: `startTransition(() => { addTransitionType('nav-forward'); router.push(href); })`.
- Wrap the map in one shared component so every page uses the same one.

### Next.js placement

- Put route boundaries in each `page.tsx`, not in a layout. Layouts stay mounted across navigations, so their `enter` and `exit` never fire, and a layout boundary around `{children}` stops the pages' own boundaries from firing.
- Persistent chrome (header, sidebar, player) gets its own `viewTransitionName` style so it stays still while the page content animates. Elements using `backdrop-filter` flicker when captured; give them a name and keep their snapshot from animating.
- A same-route navigation (`/items/[id]` to another ID) is an update, not an enter and exit. To animate it as a swap, give the boundary a `key` that changes with the ID.
- Back and forward (browser buttons, `router.back()`) don't animate, including shared elements. Don't build a feature that depends on them animating.

### Caveats

- The overlay sits above the page during the animation and swallows clicks. Keep durations short; add `::view-transition { pointer-events: none; }` if clicks during transitions matter.
- Snapshots don't scroll: scrolling during a transition looks stuck. Keep reveal durations short.
- Several updates during one animation are batched into one.
- `useEffect` runs after the animation finishes.
- Apply `border-radius` to the captured element itself, or it's lost in the snapshot.

## The browser API, without React

Same-document:

```js
function update(change) {
  if (!document.startViewTransition) return change();
  document.startViewTransition(change);
}
```

- Give shared elements a unique `view-transition-name` on both sides of the change. Only one element may hold a name at a time.
- `view-transition-class` groups elements for styling, with the same pseudo-elements as above.
- `startViewTransition({ update, types: ['nav-forward'] })` adds types, matched in CSS with `:active-view-transition-type(nav-forward)`.

Cross-document, for multi-page sites:

```css
@view-transition { navigation: auto; }
```

Both pages need the rule and must be same-origin. Supported in Chromium and recent Safari; other browsers navigate normally.

## Reduced motion

React doesn't reduce motion for you. Under `prefers-reduced-motion: reduce`, replace slides and flights with a short cross-fade, or remove the animation:

```css
@media (prefers-reduced-motion: reduce) {
  ::view-transition-group(*),
  ::view-transition-old(*),
  ::view-transition-new(*) { animation-duration: 0s !important; animation-delay: 0s !important; }
}
```

The `!important` is needed: a selector like `::view-transition-old(.slide-forward)` is more specific than `(*)` and would otherwise keep its animation.

Directional slides are the main motion-sensitivity risk; give their classes a fade-only version under this query instead of zero when the change needs to stay visible.

## Verify each path

List every navigation and Transition the app has (`<Link>`, `router.push`, each Suspense boundary, each list), and for each one confirm the boundary that should fire does, nothing else animates with it, persistent chrome stays still, and the shared pair forms. When a path doesn't animate, check in order: is it in a Transition, is the boundary before any DOM node, is `default="none"` blocking the trigger, did the type get added, and is the destination rendered at commit.

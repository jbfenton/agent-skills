# Re-renders

Work here only when the profile shows an interaction spending its time in React renders. Memoization without a profile adds code and often saves nothing.

## Do less work per render

- **Derive during render** instead of storing derived values and syncing them in an effect: one render instead of two, and no drift.
- **Initialize expensive state lazily:** `useState(() => parse(raw))`, not `useState(parse(raw))`, which parses on every render.
- **Skip `useMemo` for cheap expressions.** Memoizing a boolean or a string concatenation costs more than computing it.

## Render fewer components

- **Subscribe narrowly.** Read the derived value a component needs (`isOverLimit`), not the raw value that changes constantly (`count`), from stores and context. Split a context whose parts change at different rates.
- **Read callback-only values at call time.** A value a component needs only inside an event handler is read there (from a ref, or the store's getter), so the component doesn't re-render each time it changes.
- **Move state down.** State that changes often belongs in the smallest component that uses it, so its parent and siblings don't re-render.
- **Memoize a measured expensive child** with `memo`, and keep its props stable: hoist default objects and arrays out of the component, and use functional `setState` (`setItems(prev => …)`) so callbacks don't need the state in their dependencies.
- **Never define components inside components.** Each render creates a new type, remounting the subtree.

## Keep input responsive

- **Mark non-urgent updates** with `startTransition` (filtering a large list after typing), so typing stays immediate.
- **`useDeferredValue`** for expensive renders driven by fast input.
- **Values that change many times a second** (pointer position, scroll offset) that don't need rendering go in a ref.

## Effects

- Interaction logic (submit, track) goes in the event handler, not an effect watching state.
- Effect dependencies are primitives where possible, so they don't fire on every render because an object was recreated.
- Split an effect that does two independent things into two.

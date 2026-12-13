# Build mechanics

## Pass the native props through

A component that renders a native element accepts that element's props and passes on the ones it doesn't use:

```tsx
type ButtonProps = React.ComponentProps<"button"> & VariantProps<typeof button>

export function Button({ className, tone, size, ...props }: ButtonProps) {
  return <button type="button" className={cn(button({ tone, size }), className)} {...props} />
}
```

Callers can then add `aria-*`, `data-*`, `id`, `onKeyDown`, `form` and everything else without the component knowing about it. Put defaults before the spread (`type="button"`), so the caller can override them.

## Pass the ref through

- **React 19:** `ref` is an ordinary prop. `React.ComponentProps<"button">` already includes it, so spreading `props` passes it on.
- **React 18:** wrap the component in `forwardRef` and pass the ref to the root element. Set `displayName` on it so DevTools shows a readable name.

Check the React version in `package.json` and match what the project's other components do.

## Merge className last

Pass the caller's `className` as the last argument to the project's merge helper (usually `cn`, built on `clsx` and `tailwind-merge`). With `tailwind-merge`, the caller's `p-6` beats the component's `p-4` instead of both being applied. Without a merge helper, plain concatenation lets the order in the stylesheet decide, which is unpredictable.

## Variant maps

Use the project's variant tool. With `cva`:

```ts
const button = cva("inline-flex items-center gap-2 rounded-md font-medium focus-visible:outline-2 focus-visible:outline-focus-ring", {
  variants: {
    tone: {
      primary: "bg-accent text-on-accent hover:bg-accent-hover",
      neutral: "bg-surface-raised text-fg border border-border",
      danger: "bg-danger text-on-danger",
    },
    size: { sm: "min-h-8 gap-1.5 px-2.5 text-sm", md: "min-h-10 gap-2 px-4 text-sm", lg: "min-h-12 px-5 text-base" },
  },
  compoundVariants: [{ tone: "neutral", size: "sm", class: "border-border-strong" }],
  defaultVariants: { tone: "neutral", size: "md" },
})
```

- Colors come from token roles (`bg-accent`, `text-on-accent`), sizes from the scales (`min-h-10`, `px-4`, `text-sm`). No raw values, no stock palette.
- Every variant has a default.
- Use `compoundVariants` for real interactions between two variants, not to patch a bad split.
- States (`hover:`, `focus-visible:`, `disabled:`, `aria-invalid:`, `data-[state=open]:`) live in the same map, so the matrix in `checks.md` covers them.

## Changing the rendered element

When a caller needs the component's styling on another element (a button that is really a link):

- **`asChild`** with a Slot: the component merges its props and classes onto the single child. Use it when the project already uses Radix or shadcn; it keeps types simple.
- **`as` prop:** `<Text as="h2">`. Fine for text and layout components; its types get complicated for interactive ones.

Use whichever the project uses already. Make sure the result keeps the right semantics: a link styled as a button still navigates.

## Server and client components

When components can run on the server (Next.js App Router, other RSC setups):

- Components without state, effects, event handlers or browser APIs stay server components.
- Put `"use client"` on the smallest component that needs interactivity, not on a page or layout. A server component can pass server-rendered children into a client component.
- Props crossing into a client component must be serializable: plain data, not functions (server actions are the exception) or class instances.
- Compound components that share context are client components; their static content can still come from the server as children.

## Module-level components

Define every component at the top level of a module. A component defined inside another component's body is a new type on every render, so React remounts it and loses its state and focus.

## Keys

Keys in lists come from the data's identity (`invoice.id`), never the array index, when items can be reordered, inserted or removed.

## Vue, Svelte and React Native

The same contracts, in each framework's terms. For React Native screens, behaviour and platform rules come from `jbf-mobile-ui`:

| Pattern | React | Vue 3 | Svelte 5 | React Native |
|---|---|---|---|---|
| Default content | `children` | default slot | `children` snippet | `children` |
| Named regions | slot props | named slots | snippet props | slot props |
| Render function | function prop | scoped slot | snippet with parameters | function prop (`renderItem` for lists) |
| Compound context | `createContext` / `use` | `provide` / `inject` | `setContext` / `getContext` | `createContext` / `use` |
| Controlled value | `value` + `onValueChange` | `v-model` (`defineModel`) | `bind:value` (`$bindable`) | `value` + `onValueChange` |
| Pass props through | spread `...props` | attribute fallthrough (automatic) | spread `{...rest}` | spread `...props` onto the `View` or `Pressable` |
| Expose the element | `ref` prop | `defineExpose` / template ref | `bind:this` | `ref` prop |
| Variant map | `cva` | `cva` | `cva` | a typed map of style objects from the theme, or `cva` with NativeWind |

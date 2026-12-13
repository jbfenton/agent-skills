# Owning state

Every piece of state has one owner. Pick the lowest owner that every reader can reach.

## Local first

State only one component reads (open/closed, hover, a draft input) stays in that component. Moving it higher later is cheap; untangling state that was made global too early is not.

## Derive instead of storing

Anything that follows from props or other state gets worked out during render:

```tsx
const overdue = invoices.filter((i) => i.dueDate < today)  // derived, not stored
```

Storing it means keeping two copies in sync, usually with an effect, and the copies drift. When the computation is expensive, memoize it; still don't store it.

## Controlled and uncontrolled

When a caller may need to read or set a component's value, support both modes with one trio of props:

| Prop | Meaning |
|---|---|
| `value` | Caller owns the value (controlled) |
| `defaultValue` | Component owns it, starting here (uncontrolled) |
| `onValueChange` | Called on every change, in both modes |

Rules:

- Decide the mode once, from whether `value` was passed on the first render. Warn in development if it switches.
- In uncontrolled mode, update the internal value and call `onValueChange`. In controlled mode, only call `onValueChange`; the caller decides.
- Name the props after what they hold when there's more than one: `open`/`defaultOpen`/`onOpenChange`.
- Headless libraries already follow this pattern; match their names so the project reads consistently.

## Lifting into a provider

When parts that aren't parent and child need the same state (a dialog's footer button needs the form's values), move the state into a provider that wraps them all. Avoid syncing a child's state upward with an effect, and avoid reaching into a child with a ref to read its state: both break as soon as timing changes.

Give the context a contract in three parts:

```ts
interface UploaderContext {
  state: { files: UploadFile[]; uploading: boolean }
  actions: { add(files: File[]): void; remove(id: string): void; start(): void }
  meta: { inputRef: React.RefObject<HTMLInputElement | null> }
}
```

- `state` is what parts render.
- `actions` is what parts can do.
- `meta` is everything else parts need (refs, ids, config).

How the state is stored (`useState`, a reducer, a store, a server sync) is the provider's business alone. Swap the provider and the parts keep working. Different variant components (`shapes.md`) can each supply their own provider for the same parts.

Split a context in two when one half changes often and the other rarely, so parts that only read the stable half don't re-render on every change.

## Server data

Data loaded from the server belongs to the project's data layer: server components, React Query, SWR, a loader. Components receive it as props or read it through that layer's hooks. Copying it into local state creates a second copy that goes stale. Where that data comes from, how it's cached and how it's changed belong to the `jbf-ui-data` skill.

## URL and form state

- State that should survive a reload or be shareable (filters, tabs, pagination) belongs in the URL, through the router the project uses.
- Form fields belong to the project's form library when it has one; the component exposes the controlled/uncontrolled trio so the library can drive it.

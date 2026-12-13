---
name: jbf-ui-components
description: Designs a UI component's interface (props, variants, composed parts, state ownership, keyboard behavior) before building it on the project's primitives and tokens, then renders every variant and state. Use when creating or refactoring a reusable component, when a component's props keep growing, when building dialogs, menus, tabs or other interactive widgets, or when turning an existing project's repeated markup into shared components.
---

# UI components

A component is a **contract** with its callers: the props they pass, the parts they arrange, the state they can own, and the keys a keyboard user can press. Write the contract first, from the callers' side, then build to it and prove every variant and state honours it.

**The project wins.** Use its existing components, headless library, variant tool, file layout and naming. A new component sits beside its neighbours as if the same person wrote it.

## 1. Find what's already true

Look before designing:

- the component folders, and any component that already does this job or most of it
- the headless library in use: Radix, React Aria, Headless UI, Base UI, or shadcn (`components.json`)
- the variant tool: `cva`, `tailwind-variants`, CSS modules, or none
- the framework and version: React 18 or 19, and whether components can run on the server (Next.js App Router, other RSC setups); Vue or Svelte (see the table in `references/mechanics.md`)
- the token roles and scales: the Tokens section of `DESIGN.md`, or the token file

Then classify the request:

- **New:** nothing does this job. Design it from step 2.
- **Extend:** add a variant, size, part or state to an existing component. Keep its contract; check that the addition fits its shape (step 3), then go to step 5.
- **Refactor:** a component whose props have grown into modes, or whose state lives in the wrong place. Keep every current call site working, or list each one that has to change.
- **Retrofit:** a project, folder or route whose UI is mostly inline or duplicated markup, to be turned into a set of shared components. Read `references/retrofit.md`: it surveys the scope, plans the components, then runs steps 2–7 for each one in turn.

This step is done when every existing component that overlaps the request is named, or confirmed absent. For Retrofit, the survey in `retrofit.md` takes the place of this check.

## 2. Write the call sites

Before any implementation, write two or three uses of the component exactly as its callers would write them: the common case, and the hardest real case. Use real props and real content from the product.

Read them back. If a call site needs a comment to explain what it renders, or passes props that only make sense together, the contract is wrong: fix it here, where it costs nothing.

## 3. Choose the shape

Read `references/shapes.md`. Pick the simplest shape that makes the call sites read plainly:

| What varies | Shape |
|---|---|
| Nothing structural; a few visual options | Plain props, with `variant` and `size` as enums over a variant map |
| The structure (which parts appear, which actions exist) | Explicit variant components that compose shared parts |
| Several parts share state, and callers arrange them | Compound components over a context |
| One or two regions the caller fills | Children, or named slot props |
| The component hands data back for the caller to render | A render function (list rows, cells) |

Booleans are for independent on/off attributes that leave the structure alone: `disabled`, `loading`, `required`. A boolean that adds, removes or swaps parts is a mode, and a mode is a variant component.

## 4. Place the state

Read `references/state.md`. For each piece of state, name its owner:

- **Only this component needs it:** local state.
- **The caller may need to read or set it:** the controlled/uncontrolled trio, `value`, `defaultValue` and `onValueChange` (or the framework's equivalent).
- **Sibling parts need it:** lift it into a provider whose context exposes `state`, `actions` and `meta`. Parts read that context and never know how the state is stored.
- **It comes from the server:** the project's data library owns it; components receive it.

Values that can be computed from other state are computed during render, never stored.

## 5. Define the behavior

Read `references/behavior.md`.

- Use the native element when one fits: `button`, `a`, `input`, `select`, `dialog`, `details`.
- For a known widget (dialog, menu, popover, tabs, combobox, listbox, tooltip, disclosure), build on the project's headless library. With no library, propose one and ask before adding the dependency; if the user declines, build to the widget's contract in `behavior.md`.
- Write the **keyboard map** before building: every key the component responds to, what it does, and where focus goes on open, close and removal.
- Give every part an accessible name, and every form control a visible label and a connected error message.

## 6. Build

Follow `references/mechanics.md`:

- extend the root element's native props and pass the rest through; pass the `ref` through
- merge the caller's `className` last, with the project's merge helper
- express variants as a map over token roles and scale steps, never raw values
- keep client-only code in the smallest leaf component when components can run on the server
- define every component at module level

## 7. Check

Follow `references/checks.md`. Every item must pass:

- the call sites from step 2 compile and type-check
- the **matrix** (every variant × size × state, in every theme) renders correctly, captured at 390px and 1440px into `.design-review/`; use Storybook when the project has it, otherwise a temporary page that you remove afterwards
- the keyboard map works exactly as written, walked in a real browser
- the accessibility tree shows the right role and name for each part

If no browser tool is available, stop and tell the user the component can't be checked yet. Ask whether to enable a browser tool or finish unverified. Tell the user to add `.design-review/` to `.gitignore`.

Fix what fails and check again. Stop when everything passes, or after two fix rounds; then list what is still failing.

## Done

The final reply is the evidence. It contains:

- the branch (New, Extend, Refactor or Retrofit) and the existing components found in step 1
- the call sites and the shape chosen, with one line on why
- the state owners from step 4
- the keyboard map
- the matrix capture paths, and the result of the keyboard walk
- for a Refactor, every call site that changed
- for a Retrofit, the plan path, each component's status and instance count, the drift that was unified, and the before/after capture folders

A run without the matrix captures and the keyboard walk isn't finished.

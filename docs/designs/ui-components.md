# Design: `ui-components` skill

Renamed on 2026-12-14: `ui-components` is now `jbf-ui-components`. This doc keeps the names used when it was written.

Status: built in `skills/ui-components/` (2026-12-13).

## Job

When an agent builds or changes a UI component, it designs the component's interface first: the props, the parts, who owns the state, and how keyboard and screen-reader users operate it. It then builds that interface on the project's existing primitives and tokens, and proves every variant and state works.

It prevents these failures:

- **Boolean sprawl:** `isThread`, `isEditing`, `showFooter` and `compact` piling up on one component, until nobody can say which combinations are valid and the body is a tangle of conditionals.
- **Render-prop hatches:** `renderHeader`, `renderActions` and `renderFooter` used for structure that children would express more plainly.
- **Trapped state:** state held inside a component that siblings need, worked around by syncing it upward with effects or reaching in with refs.
- **Hand-rolled widgets:** dialogs, menus, comboboxes and tabs rebuilt from `div`s with focus, keyboard and ARIA half-done, when the project already has a headless library that gets them right.
- **Duplicates:** a second `Button` or `Modal` built beside the one the agent didn't find.
- **Leaky shells:** components that drop the native props, the `ref` or the caller's `className`, so they can't be labelled, focused, measured or adjusted.
- **Style drift:** variant classes written as ad-hoc ternaries with raw colors, instead of a variant map over the token roles.
- **Hidden variants:** variants and states that were never rendered, so a broken `ghost` + `sm` + `disabled` combination ships.

## Where it sits

- **`visual-direction`** decides the look.
- **`design-tokens`** turns the look into roles and scales. Components take colors and elevation from roles, and sizes from the scales.
- **`ui-components`** designs and builds the components that consume those tokens.
- **Later skills, out of scope here:**
  - React and Next.js performance: waterfalls, bundle size, re-renders, server components
  - app-wide state libraries
  - full accessibility audits

## Proposed shape

```
skills/ui-components/
├── SKILL.md              # steps, always loaded when the skill fires
└── references/
    ├── shapes.md         # choosing a shape: props, variant map, explicit variants, compound, slots
    ├── state.md          # owning state: local, controlled/uncontrolled, lifted providers, context contracts
    ├── behavior.md       # native elements first, headless libraries, keyboard and focus contracts per widget
    ├── mechanics.md      # prop and ref passthrough, className merging, variant maps, asChild, React 18 vs 19, client boundaries
    ├── retrofit.md       # turning a project's inline and duplicated markup into a planned set of components
    └── checks.md         # the variant × state matrix, keyboard walk, type check, captures
```

**Invocation:** model-invoked.

**Draft description:** "Designs a UI component's interface (props, variants, composed parts, state ownership, keyboard behavior) before building it on the project's primitives and tokens, then renders every variant and state. Use when creating or refactoring a reusable component, when a component's props keep growing, or when building dialogs, menus, tabs or other interactive widgets."

### Steps in `SKILL.md`

1. **Find what's already true.** Find what's already in the project:
   - the component folder and any component that already does the job, or most of it
   - the headless library in use: Radix, React Aria, Headless UI, Base UI, or shadcn's `components.json`
   - the variant tool: `cva`, `tailwind-variants`, or CSS modules
   - the React version, and whether components run on the server (Next.js App Router)
   - the token roles from `DESIGN.md`

   Then classify the request:
   - **New:** nothing does this job yet.
   - **Extend:** add a variant, size or part to an existing component.
   - **Refactor:** a component whose props have grown into modes, or whose state is in the wrong place.

   This step is done when every existing component that overlaps the request is named, or confirmed absent.

2. **Write the call sites first.** Before any implementation, write two or three real uses of the component as its callers would write them, covering the common case and the hardest one. The API is judged by how those read.

3. **Choose the shape.** Read `shapes.md`. Use these rules:
   - **Visual variations of one element:** `variant` and `size` enums through a variant map.
   - **Structural differences:** explicit variant components (`ThreadComposer`, `EditComposer`) that compose shared parts.
   - **Parts that share state and that callers rearrange:** a compound component over a context.
   - **Booleans:** only for independent on/off attributes that don't change structure, such as `disabled` or `loading`.
   - **Render props:** only when the component hands data back to the caller, such as list item renderers.

4. **Place the state.** Read `state.md`. Decide who owns each piece of state:
   - **Local:** state only this component needs stays local.
   - **Controlled and uncontrolled:** state the caller may need gets the pair `value`, `defaultValue` and `onValueChange`.
   - **Lifted:** state that siblings need moves into a provider that exposes a `state`, `actions` and `meta` contract. UI parts read that contract and never know how it's implemented.

5. **Define the behavior.** Read `behavior.md`:
   - Use native elements first.
   - For widgets with a known pattern (dialog, menu, popover, tabs, combobox, listbox, tooltip, disclosure), build on the project's headless library.
   - With no library, follow the widget's keyboard and focus contract from `behavior.md`, and ask the user before adding a dependency.
   - Write the keyboard map for the component before building it.

6. **Build.** Follow `mechanics.md`:
   - Pass native props and the `ref` through to the root element.
   - Merge the caller's `className` last.
   - Express variants as a map over token roles.
   - Keep client-only code at the leaves when components can run on the server.
   - Keep each component at module level; never define one inside another.

7. **Check.** Go through `checks.md`:
   - Type-check the call sites from step 2.
   - Render the variant × size × state matrix and capture it at 390px and 1440px into `.design-review/`. Use Storybook when the project has it; otherwise use a temporary page that gets removed afterwards.
   - Walk the keyboard map with a real browser, checking focus and the accessible name and role of each part.

**Completion criterion:** the call sites compile, every cell of the matrix renders correctly in every theme, and the keyboard map works exactly as written.

### What each reference file holds

- **`shapes.md`:** the decision rules above with a small before-and-after for each:
  - a boolean-mode component split into explicit variants
  - render props turned into children
  - a monolith turned into compound parts
  - named slots versus children
  - when a plain props component is the right answer, which is most of the time
- **`state.md`:**
  - colocating state
  - deriving values during render instead of storing them
  - the controlled and uncontrolled pair, and the bugs of switching between them
  - lifting state into a provider
  - the `state` / `actions` / `meta` contract, and swapping implementations behind it
  - handing server data to a data library instead of copying it into component state
- **`behavior.md`:**
  - native elements first (`button`, `a`, `input`, `dialog`, `details`)
  - which headless library to prefer when the project has none
  - per-widget contracts: roles, keyboard keys, where focus goes on open and close, and what Escape and outside-click do, for dialog, menu, popover, tabs, combobox, listbox, tooltip and disclosure
  - accessible names, labelling form controls and error messages, and live regions for async results
- **`mechanics.md`:**
  - extending native props and spreading the rest
  - `ref` as a prop on React 19, and `forwardRef` on 18
  - merging `className` with the project's helper (`cn`/`twMerge`)
  - variant maps with `cva` or `tailwind-variants`, defaults and compound variants
  - `asChild` and Slot for changing the rendered element, versus an `as` prop
  - `"use client"` placement and serializable props across the server/client boundary
  - stable keys
  - display names
- **`checks.md`:**
  - building the matrix
  - what to look for in each capture
  - the keyboard walk
  - reading the accessibility tree in the browser
  - what the final reply reports

## Out of scope

- React and Next.js performance: waterfalls, bundle size, re-render tuning, caching. This is a candidate for a later skill.
- App-wide state libraries: Redux, Zustand, Jotai, React Query setup.
- Next.js routing and data fetching.
- Full WCAG audits and screen-reader testing, which belong to the Accessibility & UI review group.
- Tooling for building single-file artifacts.

## Decisions

All taken as recommended on 2026-12-13, with the name `ui-components` (1).

1. **Name.** Decided: `ui-components`, for now. Alternatives considered: `component-api`, `component-contract`, `building-components`, `component-architecture` and `composable-components`.
2. **Split the group.** Build only component API design now (recommended). The performance rules, Next.js App Router patterns and state libraries in this group become a separate `react-performance` skill later, or get dropped. One skill covering all of it would be the sprawl the other two skills avoided.
3. **Frameworks.** React first, with a short table mapping each pattern to Vue and Svelte equivalents (slots, provide/inject, snippets) (recommended). Alternatives: React only, or fully framework-neutral.
4. **Headless libraries.** Always build on the project's headless library when it has one. When it has none, propose one for complex widgets and ask before adding it (recommended). The alternative is to hand-build to the keyboard contracts by default.
5. **Accessibility depth.** Include the keyboard and focus contract for each widget, which is what's needed to build it correctly (recommended). Audits and screen-reader testing wait for the accessibility skill.
6. **Verification.** Require the variant × state matrix captures and a keyboard walk, the same evidence standard as the other two skills (recommended). The alternative is a type check plus captures for visual components only.
7. **Where the matrix lives.** Use Storybook when it exists, and otherwise a temporary page that's removed after the check (recommended). The alternative is to always leave a permanent demo page.
8. **Recording.** Leave `DESIGN.md` alone and let the component's own types and stories document it (recommended). The alternative is to add a Components section to `DESIGN.md` listing shared components and their rules.

## Revision 2: Retrofit branch (2026-12-13)

A fourth branch for projects whose UI is mostly inline or duplicated markup. It works at project scale, from a written plan (`.design-review/components-plan.md`) that can span sessions:

1. **Survey:** existing components, repeated class strings and structures, hand-rolled widgets, and before captures of every screen.
2. **Inventory:** candidates that appear twice or more with the same intent, plus any hand-built widget. Each records its instances, and its variations sorted into variants, structural differences and drift.
3. **Order:** primitives, then composites, then sections; most instances first.
4. **Plan and approval:** the plan file, confirmed by the user.
5. **Per component:** steps 2–7, then replacement in batches against the before captures, then deleting the duplicates it replaced.
6. **Finish:** the searches come back clean and the after captures match the before captures apart from the listed drift.

It is named Retrofit to match `design-tokens`, and it runs after that skill's Retrofit, because variant maps need token roles.

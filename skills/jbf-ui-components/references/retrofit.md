# Retrofitting a project into components

For a project whose UI is mostly inline markup: the same button classes pasted across forty files, three hand-rolled modals, a `Card`, a `PanelCard` and a `BoxCard` doing one job. The goal is a small set of shared components that the pages are rebuilt from, with every page looking the same afterwards apart from listed changes.

This is a project-scale job that can span several sessions, so it works from a written plan: `.design-review/components-plan.md`.

## Tokens come first

Variant maps are written over token roles and scales. If `jbf-ui-tokens` hasn't been run, or the styled code is full of raw values, run the `jbf-ui-tokens` skill's Retrofit branch first. Components extracted over raw values would have to be rebuilt.

## 1. Survey

Work through the scope the user gave (the whole app, one folder, one route), and collect:

- **Existing components:** every file that exports a component, grouped by job. Near-duplicates (`Button`, `PrimaryButton`, `BtnLarge`) are one candidate.
- **Repeated markup:** class strings and element structures that appear in several files. Search for:
  - the most frequent `className`/`class` values: list them with counts
  - native interactive elements with long class strings: `<button`, `<a`, `<input`, `<select`, `<textarea`
  - repeated structural pairs: a heading followed by a paragraph and a link inside one box, a label followed by an input and an error message
- **Hand-rolled widgets:** `onClick` on a `div` or `span`, `role="dialog"`, `role="menu"`, `aria-expanded`, fixed overlays with a backdrop, outside-click listeners, files with `Modal`, `Dropdown`, `Popover`, `Tooltip`, `Tabs` in the name.
- **Before captures:** capture every screen in scope at 390px and 1440px into `.design-review/before/`. These are the reference for "nothing moved".

The survey is done when every file in scope has been searched, and every match is either assigned to a candidate or marked as a one-off.

## 2. Inventory

Turn the survey into candidates. A pattern becomes a candidate when it appears in two or more places with the same intent, or when it is a known widget (`behavior.md`) built by hand even once. A pattern used once, with no widget behavior, stays inline.

For each candidate, record:

- **Name** in the project's naming style.
- **Instances:** every `file:line` it replaces.
- **Variations seen**, sorted into:
  - visual options that become variants (`tone`, `size`),
  - structural differences that become separate variant components or compound parts (`shapes.md`),
  - drift: differences with no purpose (padding 14px here, 16px there), which get unified.
- **Shape and widget type**, if it has behavior.
- **Depends on:** other candidates it is built from.

## 3. Order

Build from the bottom up, so each component can use the ones before it:

1. **Primitives:** button, link, input, select, checkbox, badge, icon, text.
2. **Composites:** field (label + control + error), card, dialog, menu, tabs, table.
3. **Sections:** page header, empty state, list row, form layouts.

Within each tier, start with the candidate that has the most instances.

## 4. Write the plan and get approval

Write `.design-review/components-plan.md`:

```markdown
# Component plan
Scope: <folders or routes>
Tokens: <jbf-ui-tokens run? token file path>

| # | Component | Tier | Shape | Instances | Depends on | Status |
|---|---|---|---|---|---|---|
| 1 | Button | primitive | variant map (tone, size) | 43 | — | planned |

## Drift to unify
- <component>: <the differing values> → <the value they become>

## Left inline
- <pattern>: <why>
```

Present the inventory, the order and the drift list, and wait for the user to confirm before building, unless they said to proceed or the run is unattended. They may merge, split, rename or drop candidates.

## 5. Build and replace, one component at a time

For each component in order:

1. Run steps 2–7 of `SKILL.md` for it. Take the call sites in step 2 from real instances: the most common one and the most unusual one. The matrix covers every variation the inventory found.
2. Replace its instances in batches of a few files. After each batch, run the build and look at the affected screens.
3. Compare the affected screens with `.design-review/before/`. Every visible difference is either listed in the drift section, or a bug to fix before the next batch.
4. Delete the duplicates it replaced (`PrimaryButton`, `BtnLarge`), once nothing imports them.
5. Set its status in the plan to `done`, with the count of instances replaced.

If the session ends part-way, the plan holds the state: the next session reads it and continues from the first component not marked `done`.

## 6. Finish

When every component in the plan is `done`:

- rerun the survey searches over the scope: the repeated class strings and hand-rolled widgets are gone, apart from the patterns listed under "Left inline"
- capture every screen again into `.design-review/after/` and compare with `before/`: only the listed drift differs
- remove any temporary matrix pages

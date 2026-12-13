---
name: jbf-ui-tokens
description: Builds and maintains a layered design-token system (primitives, semantic roles, themes) and wires it into CSS or Tailwind. Use when creating tokens or a theme, adding dark mode or a brand, moving hardcoded colors and sizes onto tokens, matching the look of an existing website, or setting up Tailwind's theme.
---

# Design tokens

Every color, size, font, radius, shadow and duration in the UI comes from a named token. Components ask for a color **role** ("fg-muted", "surface-raised"), never for a raw value or a palette step, and take sizes from the scales. A theme is a different answer to the same roles. This skill builds that system, moves code onto it, and proves it holds in every theme.

**The project wins.** Keep the token format, file layout and naming the project already uses, and extend them. One source of truth for values, always.

## 1. Find what's already true

Read `DESIGN.md` at the project root if there is one. Then find every token source:

- CSS custom properties in global stylesheets
- the Tailwind setup: an `@theme` block (v4) or a `tailwind.config.*` file (v3)
- `components.json` (shadcn), which implies its variable contract
- token JSON files and any build step that turns them into CSS
- theme providers or theme-switching code

Count the hardcoded values in styled code with the search patterns in `references/retrofit.md`. Then classify the request:

- **Create:** no token system exists. Build one from `DESIGN.md`, or from the look the code already shows.
- **Extract:** the user wants the look and feel of a live website. Read `references/extract.md`, produce the draft it describes, and continue as Create with the draft as the source of the look. When the project already has a token system, keep its structure and replace its primitives with the extracted values.
- **Retrofit:** a look exists but its values are hardcoded or scattered. Consolidate them into tokens so that the rendered output stays the same.
- **Extend:** a system exists. Add a token, role, theme or brand inside its conventions. Read `references/layers.md` for the naming and the test of what earns a token, then go to step 4.

This step is done when every token source is listed by path, or confirmed absent, and the hardcoded-value count is written down.

## 2. Choose where tokens live

The stack decides:

| Stack | Token home |
|---|---|
| Tailwind v4 | CSS custom properties, exposed through `@theme` (`references/tailwind.md`) |
| Tailwind v3 | CSS custom properties, referenced from `tailwind.config.*` |
| No Tailwind | CSS custom properties in one tokens stylesheet |
| Existing JSON pipeline | The existing JSON format; add to it and rebuild |
| React Native | A typed theme object in TypeScript, or NativeWind's theme when the project uses it (`references/react-native.md`) |

Use OKLCH for new color values unless the project already uses another format.

## 3. Design the layers

Read `references/layers.md` and `references/scales.md`. Build three layers, each pointing only at the one below:

1. **Primitives:** the raw scales (color ramps, space, type, radius, elevation, motion, z-index).
2. **Roles:** what a value is for: surfaces, text levels, borders, accent, status, focus ring, spacing roles. Every fill role has a matching foreground role.
3. **Component tokens:** only where a component needs a setting that themes or brands change.

Write the role list before choosing values: each role, and the primitive it points to in every theme. Carry the named palette and type from `DESIGN.md` (or the extraction draft) into the primitives, so the look is recognisable in the system.

This step is done when every role has a primitive in every theme.

## 4. Define themes

Read `references/theming.md`. A theme overrides roles and nothing else. Cover:

- every theme the product ships, with the system preference as the default and a user override when the product offers one
- the `color-scheme` property for each theme
- a correct first paint on server-rendered pages
- reduced motion, through the motion tokens
- forced colors

## 5. Write and wire

Write the token file. Connect it to the stack: for Tailwind, follow `references/tailwind.md`. Clear the framework's stock scales that your primitives replace, so the project's tokens are the only ones on offer.

## 6. Move code onto tokens

For Retrofit, and for every file this change touches, follow `references/retrofit.md`: replace hardcoded values in batches, one component or file at a time. A value with no exact token **snaps** to the nearest step. List every snap that visibly changes the output.

Colors and elevation in components come from roles and component tokens; color primitives appear only inside the token file. Space, type and radius come straight from their scale steps (`p-4`, `text-sm`, `rounded-md`), because a size step means the same thing in every theme.

## 7. Check

Go through `references/checks.md` and record each result. Every item must pass:

- every token reference resolves, with no cycles
- the touched files contain no hardcoded values and no stock framework values
- every text-on-surface pair the roles allow passes contrast in every theme, by computed ratio
- the build passes

Then capture renders into `.design-review/` at 390px and 1440px:

- **Theme created or changed, or Extract:** every theme at both widths, plus hover, focus and disabled states of the main controls. After an Extract, compare each capture side by side with the source captures and list where the result still differs.
- **Retrofit or Extend without a theme change:** one capture of the most-affected screen, compared with a capture from before the change, to confirm nothing moved beyond the listed snaps.

If no browser tool is available, stop and tell the user the result can't be checked yet. Ask whether to enable a browser tool or finish unverified. Tell the user to add `.design-review/` to `.gitignore`.

## 8. Record it

Add or update a **Tokens** section in `DESIGN.md`:

```markdown
## Tokens
- Source: <path to the token file; how it reaches the framework>
- Layers: primitives → roles → component tokens; components take colors and elevation from roles, sizes from the scales
- Naming: <the grammar, with two examples>
- Themes: <each theme and how it's selected>
- Rules: <lasting decisions specific to this system>
```

Values live in the token file. The palette in `DESIGN.md` records the intent behind them; when the two disagree, the code is right and `DESIGN.md` gets updated to match.

## Done

The final reply is the evidence. It contains:

- the branch taken (Create, Extract, Retrofit or Extend) and the token file path
- the role list, or the roles added
- the hardcoded-value count before and after, for the touched files
- the contrast results per theme
- every snap that visibly changed the output
- the capture paths, and for an Extract the remaining differences from the source and any font substitutes
- whether `DESIGN.md` was written or updated

A run without the contrast results and captures isn't finished.

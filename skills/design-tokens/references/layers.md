# Layers and naming

## The three layers

| Layer | Holds | Points at | Changes when |
|---|---|---|---|
| Primitive | Raw values on a scale: `--blue-600`, `--space-4` | Nothing (literal values) | The brand or the scales change |
| Role | Purpose: `--fg-muted`, `--surface-raised` | Primitives | The theme or brand changes |
| Component | One component's setting: `--button-radius` | Roles (or primitives for size scales) | One component needs a knob that themes turn |

Each layer points only one step down. Color and elevation reach components only through roles and component tokens. Size scales (space, type, radius) are the exception: their steps mean the same thing in every theme, so components use them directly (`p-4`, `text-sm`, `rounded-md`).

That split is what lets one override block re-theme the whole product: every color decision passes through a role.

## Naming grammar

`{category}-{role}-{variant}-{state}`, in kebab-case, dropping parts that don't apply:

- `color-fg-muted`, `color-accent-hover`, `color-border-strong`
- `space-inset-sm`, `space-stack-lg`
- `button-bg-active`, `input-border-invalid`

Rules:

- Name roles by purpose. `danger` survives a rebrand; `red` doesn't.
- Name primitives by scale position: `gray-100`…`gray-950`, `space-1`…`space-16`, `text-xs`…`text-4xl`.
- One spelling per idea across the system: pick `muted` or `subtle` for a level, not both for the same level.
- State suffixes: `-hover`, `-active`, `-focus`, `-disabled`, `-invalid`, `-selected`.
- In Tailwind v4, write roles without the category (`--surface`, `--fg-muted`) and let `@theme inline` add the namespace that makes utilities (`--color-surface`); see `tailwind.md`.

## The minimum role set

Start every system with these, then add only what the product needs.

**Color**

- Surfaces: `surface` (page), `surface-raised` (cards, popovers), `surface-sunken` (wells, inputs), `surface-inverse`
- Foreground (text and icons): `fg` (body), `fg-muted` (secondary), `fg-faint` (placeholders, which still need 4.5:1, and disabled controls), `fg-inverse`. Use `fg`, not `text`: in Tailwind a `text` color role becomes `text-text-muted`, and `text-*` already names the font sizes.
- Borders: `border` (default), `border-strong` (inputs, dividers that must be seen)
- Accent: `accent`, `accent-hover`, `accent-active`, `on-accent`
- Status: `success`, `warning`, `danger`, `info`, each with `on-<status>` and a soft background variant for banners
- Focus: `focus-ring`
- Overlay: `scrim` behind dialogs

Every fill role has an **on** role for content placed on it. That pairing is what step 7's contrast matrix tests.

**Space and shape**

- Insets (padding) and stacks (vertical gaps) at three or four sizes each
- Control height(s), radius for controls and for containers
- Elevation levels for raised surfaces, popovers and dialogs

## What earns a token

A value becomes a token when it is reused, or when a theme or brand changes it. A value used once by one component, that no theme touches, stays local in that component, written in terms of existing tokens where it can be (`calc(var(--space-4) * 3)`).

Signs of sprawl, to fix as you go:

- two tokens with the same value and the same purpose: merge them
- a component token that only renames a role and no theme changes: use the role
- a token named after its value (`--color-1f2937`, `--padding-17`): find its purpose, or remove it

## Changing or removing a token

1. Add the new token.
2. Point the old name at the new one, with a comment naming the replacement.
3. Move usages over.
4. Remove the old name once nothing uses it.

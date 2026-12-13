# Wiring tokens into Tailwind

Check the installed version in `package.json` first. v4 is configured in CSS; v3 in `tailwind.config.*`.

## Tailwind v4

Tailwind v4 reads its theme from `@theme` blocks in CSS. Each variable's namespace decides which utilities it creates: `--color-*` makes `bg-*`, `text-*`, `border-*`; `--spacing-*`, `--radius-*`, `--shadow-*`, `--font-*`, `--text-*`, `--ease-*`, `--animate-*` and `--breakpoint-*` work the same way.

Keep the primitives and the per-theme role blocks in plain CSS, and expose the **roles** to Tailwind with `@theme inline`, which tells Tailwind the value is a reference to resolve at runtime:

```css
@import "tailwindcss";

/* Primitives and roles: plain CSS, overridden per theme */
:root {
  --gray-50: oklch(98% 0.005 250);
  --gray-950: oklch(16% 0.01 250);
  --surface: var(--gray-50);
  --fg: var(--gray-950);
}
[data-theme="dark"] {
  --surface: var(--gray-950);
  --fg: var(--gray-50);
}

/* Clear stock namespaces this system replaces, then expose roles */
@theme inline {
  --color-*: initial;
  --color-surface: var(--surface);
  --color-fg: var(--fg);
}

@custom-variant dark (&:where([data-theme="dark"], [data-theme="dark"] *));
```

Points to get right:

- `--color-*: initial` removes the stock palette, so `bg-slate-800` stops existing and agents can only reach for roles. Clear each namespace your scales replace (`--spacing-*`, `--radius-*`, `--shadow-*`, `--font-*`, `--text-*`). Leave a namespace alone when you're keeping Tailwind's stock scale for it, such as spacing. After clearing `--font-*`, define `--font-sans` and `--font-mono` again: Tailwind's base styles read them for the default body and code fonts.
- Expose roles, not primitives, as utilities. If a primitive utility is genuinely needed (charts, illustrations), expose that ramp deliberately and say so in `DESIGN.md`.
- The `@custom-variant dark` line makes the `dark:` variant follow your theme attribute. With tokens, `dark:` should be rare; most dark styling comes from the role overrides.
- An arbitrary value in a class (`bg-[#1f2937]`, `p-[13px]`, `rounded-[10px]`) is a missing token. Add the token or use an existing one.
- Opacity modifiers (`bg-accent/10`) work on OKLCH and hex values. A soft variant used often deserves its own role.

## Tailwind v3

Keep the tokens in CSS custom properties, and point the config at them:

```js
// tailwind.config.js
module.exports = {
  darkMode: ["selector", '[data-theme="dark"]'],
  theme: {
    colors: {            // replaces the stock palette (no `extend`)
      surface: "var(--surface)",
      fg: "var(--fg)",
      transparent: "transparent",
      current: "currentColor",
    },
    extend: {
      borderRadius: { md: "var(--radius-md)" },
    },
  },
};
```

Defining `theme.colors` directly, instead of under `extend`, removes the stock palette. Colors defined as `var()` lose opacity modifiers unless the variable holds bare channels; if the project needs modifiers, follow the format it already uses.

## shadcn/ui

When `components.json` exists, the components already read a fixed set of variables: `--background`, `--foreground`, `--card`, `--popover`, `--primary`, `--secondary`, `--muted`, `--accent`, `--destructive`, `--border`, `--input`, `--ring`, `--radius`, `--chart-*` and `--sidebar-*`, most fills with a `-foreground` pair. Treat those names as the project's role layer. Point them at your primitives, add any roles the product needs beyond them, and leave the names as they are so the components keep working.

# Moving code onto tokens

The goal is a system in place and code that reads from it, with the rendered output unchanged apart from listed snaps.

## Find the hardcoded values

Search styles and markup, excluding `node_modules`, build output and the token file itself. Patterns for a regex search tool such as `rg`, one per line under its comment:

```text
# Hex colors
#[0-9a-fA-F]{3,8}\b
# Functional colors
\b(rgb|rgba|hsl|hsla|oklch|oklab|lab|lch)\(
# Pixel and rem lengths in declarations
:\s*[^;]*\b\d+(\.\d+)?(px|rem)\b
# Tailwind arbitrary values
\w-\[[^\]]+\]
# Stock Tailwind palette
\b(bg|text|border|ring|fill|stroke|from|to|via)-(slate|gray|zinc|neutral|stone|red|orange|amber|yellow|lime|green|emerald|teal|cyan|sky|blue|indigo|violet|purple|fuchsia|pink|rose)-\d{2,3}\b
# Inline styles
style=\{\{|style="
# Raw durations and z-index
\b\d+m?s\b
z-index:\s*\d+
```

Expect false positives: `1px` borders, `0`, values inside SVG paths, IDs that look like hex. Check each hit, and count only real ones. Write the count per file; the final reply reports it before and after.

## Group by intent

List every distinct value with how often it appears and where. Then group values that do the same job: `#1f2937`, `#1e293b` and `#222` used for body text are one intent ("body text") written three ways. Each group becomes one role, pointing at one primitive.

A group deserves its own role when it has a distinct purpose (a sidebar surface that is darker than the page on purpose). A group is noise when it is the same purpose drifting (three grays for body text). Ask when you can't tell and the difference is visible.

## Snap

A value with no exact token moves to the nearest step: 15px padding becomes `space-4` (16px), a 7px radius becomes `radius-md` (8px). Snapping is how the scales take over. Keep a list of every snap whose change is visible at normal size: a color that shifts, spacing that moves by more than 2px, a size that reflows text. The final reply includes that list.

When a cluster of values sits between two steps and is used deliberately (a whole layout built on 18px), add the step to the scale instead of snapping all of them.

## Replace in batches

1. Write the token file and wire it (steps 2–5) before changing any component.
2. Work one component or one file at a time. In each batch, replace the values, then run the build and look at the affected screen.
3. Replace roles before component tokens: most components only need roles.
4. Leave third-party code and generated files alone; theme them through the variables they expose.
5. Rerun the search at the end. The touched files should have no real hits left.

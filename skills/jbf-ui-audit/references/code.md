# Reading the code

Use this for the Code review branch, and in a Page audit to find failures in states the walks didn't reach. A pattern match is a lead, not a finding: open the file and confirm the problem in context before reporting it.

## Scope

- **Pull request or diff:** `git diff <base>...HEAD -- '*.tsx' '*.jsx' '*.vue' '*.svelte' '*.html' '*.css'` and the files it touches. Report only on lines the change adds or alters, plus pre-existing problems in the same component, marked as pre-existing.
- **Files or folders:** every UI file in them.

## Search patterns

Run each with `rg -niP '<pattern>'` over the files in scope: `-P` for the lookaheads, `-i` so JSX (`onClick`, `tabIndex`) and HTML, Vue and Svelte (`onclick`, `tabindex`) both match. The text after `#` is the note, not part of the pattern.

```
<(div|span|li)[^>]*\bonClick                          # clickable non-interactive element → 2.1.1
role="button"                                         # check tabIndex=0 and Enter/Space handling, or use <button>
tabIndex=\{?["']?[1-9]                                # positive tabindex → 2.4.3
outline-none|outline:\s*none|outline:\s*0\b           # check a focus-visible replacement exists → 2.4.7
<img(?![^>]*\balt=)                                   # image with no alt → 1.1.1
alt=["'](image|photo|picture|icon|logo)?["']          # empty-meaning or placeholder alt; check if the image informs → 1.1.1
<(input|select|textarea)(?![^>]*(aria-label|aria-labelledby|id=))   # control that can't have a label → 3.3.2 / 4.1.2
placeholder=                                          # check a visible label exists too → 3.3.2
onPaste                                               # check it doesn't call preventDefault → 3.3.8
autoComplete=["']off                                  # on personal-data fields → 1.3.5
user-scalable=no|maximum-scale=1                      # zoom blocked → 1.4.4
aria-hidden=["']?true                                 # check no focusable children → 4.1.2
<a(?=[\s>])(?![^>]*href)                              # anchor without href used as a button → 2.1.1
href=["']#["']|href=["']javascript:                   # link used as a button → 4.1.2
onMouseDown|onPointerDown                             # action on press, not release → 2.5.2
onMouseEnter|onMouseOver                              # hover-only content; check focus equivalent → 2.1.1 / 1.4.13
transition:\s*all|transition-all                      # interface rule: list properties
autoFocus                                             # interface rule: justified?
<h[1-6]                                               # list all headings per page, check levels → 1.3.1
lang=                                                 # confirm <html lang> exists in the root layout → 3.1.1
```

## Patterns that need reading, not searching

- **Icon-only buttons:** find icon components rendered as the only child of a `button` or link, and check for `aria-label` or visually hidden text.
- **Custom widgets:** any component named like a menu, dropdown, select, combobox, tabs, dialog, modal, popover or tooltip that isn't built on the project's headless library. Read it against `widgets.md` and `jbf-ui-components`' `behavior.md`.
- **Live regions:** find toast, notification and status components; check the region is rendered before messages are written into it.
- **Forms:** read each form component for labels, error wiring (`aria-describedby`, `aria-invalid`), `autocomplete`, and focus on submit errors.
- **Route changes:** in single-page apps, check the title updates per route and focus moves or the change is announced.
- **Color values:** colors written directly in components instead of token roles; contrast can't be trusted there (`jbf-ui-tokens` owns the fix).
- **Motion:** animations with no `prefers-reduced-motion` handling and no motion tokens (`jbf-ui-motion` owns the fix).

## What a Code review can't decide

List these as "not checked" in the report: contrast of computed colors, focus order, focus visibility, reflow and zoom, real announcements, and anything in a state the code doesn't make obvious. Recommend a Page audit for them.

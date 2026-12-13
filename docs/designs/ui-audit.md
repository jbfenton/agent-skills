# Design: UI audit skill (accessibility and interface review)

Renamed on 2026-12-14: `ui-audit` is now `jbf-ui-audit`. This doc keeps the names used when it was written.

Status: built in `skills/ui-audit/` (2026-12-14).

This covers checking an existing UI: does it meet WCAG 2.2 AA, and does it follow the interface details that make a product feel solid (forms, focus, touch, content handling, theming, locale). It proposes **one skill**, `ui-audit`, which finds problems, ranks them, and fixes them through the skill that owns each area.

## The job

When an agent is asked to "check accessibility", "review my UI", audit a page before launch, or review a UI change in a pull request, it:

1. decides the scope (a diff, some files, some pages or a whole flow)
2. runs an automated scan where a page can be rendered
3. walks what automation can't check: keyboard, focus, the accessibility tree, zoom and reflow, announcements, forms and errors
4. reads the code for the patterns that cause those failures
5. writes a ranked findings report, each finding tied to a WCAG criterion or a named interface rule, a location and a fix
6. fixes what the user approves, then re-checks

It prevents these failures:

- **Automation as the whole audit:** a clean axe run reported as "accessible", when scanners catch only part of the problems.
- **Checklist dumping:** every WCAG criterion recited, none checked against the actual page.
- **ARIA patching:** `role` and `aria-*` added on top of a `div`, where a native element would fix it.
- **Unverifiable findings:** "contrast may be low" with no measured ratio, element or location.
- **Wrong severity:** a missing `lang` attribute ranked beside a form nobody can submit with the keyboard.
- **Fixes that fight the system:** contrast fixed with a raw hex value instead of a token role, or a widget rebuilt by hand when the project has a headless library.

## Where it sits

`ui-audit` checks; the other skills own the fixes.

| Finding about | Fixed through |
|---|---|
| Contrast, focus ring color, theme gaps | `design-tokens` (roles, then re-check contrast) |
| Widget roles, keyboard maps, names, labels | `ui-components` (`behavior.md`) |
| Reflow, zoom, touch targets, overflow | `responsive-layout` |
| Reduced motion, autoplay, animation | `ui-motion` |
| Hierarchy, copy, visual quality | `visual-direction` |
| Speed and layout shift | `react-performance` |

`visual-direction`'s fresh-eyes review stays a design review of a surface it just built. `ui-audit` is the standalone, standards-based check of anything, built by anyone.

## Proposed shape

```
skills/ui-audit/
├── SKILL.md
└── references/
    ├── automated.md     # running axe in the browser or through the project's test setup; reading and de-duplicating results
    ├── manual.md        # the walks: keyboard and focus, accessibility tree, zoom and reflow, text spacing, forms and errors, announcements, media
    ├── wcag.md          # WCAG 2.2 A and AA criteria grouped by what to check, with how to test each and the common failure
    ├── widgets.md       # frequently missed widget, live-region and structure failures (current page, menus, tabs, combobox, toasts, hidden-but-focusable)
    ├── interface.md     # non-WCAG interface rules: forms, focus, touch, content handling, images, navigation state, theming, locale, hydration
    ├── code.md          # what to search for in a diff or files: patterns that signal each failure, for review without a browser
    ├── screen-readers.md # a short test script per screen reader for the user to run, and what to listen for
    └── report.md        # the findings format, severity scale, and the summary table
```

### Steps

1. **Find what's already true.** The framework, the component and headless libraries, the token roles, any accessibility tooling already installed (axe, `@axe-core/playwright`, `eslint-plugin-jsx-a11y`, Storybook's a11y addon), and any stated target (WCAG 2.2 AA unless the user says otherwise). Then classify the request:
   - **Code review:** a diff or some files, no rendered page needed. Read `code.md`, go to step 4.
   - **Page audit:** one or more rendered pages or flows. Every step.
2. **Scope it.** List the pages and the states inside each (empty, loading, error, open menus and dialogs, logged in and out). A flow audit lists its steps. This step is done when every page and state to check is named.
3. **Check the rendered UI.** For each page and state: run the automated scan (`automated.md`), then each walk in `manual.md`. Measure, don't estimate: contrast ratios, target sizes, the reading order.
4. **Read the code.** For each finding, find the source location. Then search the code in scope for the patterns in `code.md` that rendering can miss (handlers on non-interactive elements, removed outlines, blocked paste, missing `autocomplete`).
5. **Write the report** in `.design-review/audit/report.md` with `report.md`'s format: one finding per problem, with severity, the WCAG criterion or interface rule, `file:line`, what a user experiences, and the fix and the skill that owns it. Group repeats of one cause into one finding with every location.
6. **Fix, with approval.** Show the summary, ask which findings to fix, then fix them through the owning skills' rules. Re-run the checks that found each one.

**Done** when every page and state in scope has been scanned and walked, every finding has a location and a severity, and the reply contains the summary table, what was fixed and re-checked, and the manual screen-reader script for what an agent couldn't hear.

## Out of scope

- Native mobile accessibility (SwiftUI, Jetpack Compose, React Native). Mobile web is in.
- Legal compliance claims and conformance statements (VPATs). The report says what was checked, never that a product is compliant.
- Setting up CI accessibility testing from scratch. The skill may add checks to a test setup that already exists.
- Usability testing with disabled users. The report recommends it; an agent can't stand in for it.

## Decisions

All taken as recommended on 2026-12-14.

1. **How many skills.** One skill, `ui-audit`, covering both the WCAG audit and the interface rules (recommended). They share the same moment (checking finished UI), the same walks and the same report. The alternatives are two skills (an accessibility audit and a UI review) or spreading the rules into the existing build skills only.
2. **Name.** `ui-audit` (recommended), matching `ui-components` and `ui-motion`. Alternatives: `accessibility-audit`, `ui-review`, `a11y-audit`.
3. **Standard.** WCAG 2.2 Level AA as the default target, with A and AA criteria covered; AAA only when the user asks (recommended). The alternative is to include selected AAA criteria by default.
4. **Automated scanning.** Use the project's axe setup when it exists. Otherwise inject `axe-core` into the page through the browser tool, from the project's `node_modules` when installed, and ask before adding it as a dev dependency or loading it from a CDN (recommended). The alternative is to skip automation and rely on the manual walks.
5. **Screen readers.** The agent checks the accessibility tree (roles, names, states, live regions) in the browser, and writes a short screen-reader test script for the user to run with VoiceOver or NVDA. It drives a real screen reader only when the project already has an automation tool for it (recommended). The alternative is to treat the accessibility tree as enough.
6. **Code review without a browser.** Include a Code review branch that works on a diff or files with no rendered page, for pull requests (recommended). The alternative is to always require a rendered page.
7. **Interface rules.** Keep a pruned set of non-WCAG rules: forms, focus, touch, content handling, images, navigation state, theming, locale and hydration. Leave copy style to `visual-direction` (it uses sentence case, which conflicts with a Title Case rule) and speed to `react-performance` (recommended). The alternative is to include the full rule set.
8. **Fix or report.** Report first, then fix what the user approves (recommended). An audit is often for someone else, and some fixes change the design. The alternative is to fix everything automatically.
9. **Where results go.** `.design-review/audit/`, holding the report, the axe output and captures (recommended). The alternative is a separate `.a11y-review/` folder.

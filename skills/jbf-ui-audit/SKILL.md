---
name: jbf-ui-audit
description: Audits an existing UI for WCAG 2.2 AA accessibility and interface quality (forms, focus, touch, content handling, theming, locale), with an automated scan, keyboard and accessibility-tree walks, and code search, then writes a ranked findings report and fixes what the user approves. Use when asked to check accessibility, audit a page or flow, review UI code or a pull request for accessibility, or prepare a UI for launch.
---

# UI audit

An audit is **evidence**: every finding names what a user experiences, where it happens (`file:line` and the page), the WCAG criterion or interface rule it breaks, and how it was observed. Automation finds a part of the problems; the walks find the rest. A clean scan alone is never the result.

**The project wins** when fixing: fixes use its native elements, headless library, token roles and patterns, through the skill that owns each area.

## 1. Find what's already true

Look before checking:

- the framework, the component and headless libraries, and the token roles (`DESIGN.md`, the token file)
- accessibility tooling already installed: `axe-core`, `@axe-core/playwright`, `jest-axe`, `eslint-plugin-jsx-a11y`, Storybook's a11y addon, Playwright or Cypress
- the target: WCAG 2.2 Level AA unless the user names another; AAA criteria only when asked

Then classify the request:

- **Code review:** a diff, a pull request or some files, with no rendered page. Read `references/code.md` and go to step 4.
- **Page audit:** one or more pages or flows in a running app. Run every step.

This step is done when the tooling and the target are listed.

## 2. Scope it

List every page to check, and the states inside each: empty, loading, error, success, each menu, dialog and drawer open, signed in and out, each theme. A flow (sign-up, checkout) lists every step and its error states.

This step is done when every page and state is named. Ask the user to confirm the scope when it's more than about five pages.

## 3. Check the rendered UI

For each page and state, in a real browser against the dev server:

1. **Scan** with `references/automated.md`. Save the raw results to `.design-review/audit/axe/`.
2. **Walk** each check in `references/manual.md`: keyboard and focus, the accessibility tree, zoom and reflow, text spacing, contrast, forms and errors, announcements, motion and media.
3. For custom widgets and dynamic content, check every item in `references/widgets.md`.
4. For interface quality, check `references/interface.md`.

Measure instead of estimating: contrast ratios, target sizes, the focus order as a list. Look up how to test a criterion in `references/wcag.md` when a check needs it.

If no browser tool is available, stop and tell the user the audit can't be done yet. Offer the Code review branch instead, and ask which they want.

## 4. Read the code

In a Page audit, find the source location of every finding from step 3. In both branches, search the code in scope for the patterns in `references/code.md`; they catch failures in states step 3 didn't reach.

A Code review reports only what the code shows, and lists the checks that need a rendered page as not done.

## 5. Write the report

Follow `references/report.md`. Write `.design-review/audit/report.md`:

- one finding per cause, with every location it appears in
- a severity: blocker, serious, moderate or minor
- the WCAG criterion (number and name) or the interface rule
- what a user experiences, the evidence, and the fix
- the skill that owns the fix

Tell the user to add `.design-review/` to `.gitignore`.

## 6. Fix, with approval

Show the summary table and ask which findings to fix. Then fix each through its owner:

| Finding about | Follow |
|---|---|
| Contrast, focus ring, theme gaps | `jbf-ui-tokens`: change the role's primitive, never a raw value in the component |
| Roles, names, keyboard, widgets | `jbf-ui-components` and its `behavior.md` |
| Reflow, zoom, overflow, target size | `jbf-ui-layout` |
| Reduced motion, autoplay, flashing | `jbf-ui-motion` |
| Headings, copy, link text | `jbf-ui-direction` and its `copy.md` |

Prefer the native element over ARIA added to a generic one. Re-run the check that found each finding, and mark it fixed only when that check passes. Stop after two fix rounds and list what is still open.

For a Page audit, write `.design-review/audit/screen-reader-script.md` from `references/screen-readers.md` for the flows in scope, so the user can confirm what an agent can't hear.

## Done

The final reply is the evidence. It contains:

- the branch, the target standard, and the pages and states checked
- the summary table from the report, and its path
- which findings were fixed, each with the re-check that passed
- the checks not done and why (no browser, states that couldn't be reached)
- for a Page audit, the screen-reader script's path

The reply never says the product "is accessible" or "is compliant". It says what was checked and what was found.

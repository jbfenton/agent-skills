# Checks

Run every check and record the result. The component is finished when all of them pass.

## 1. The call sites compile

Put the call sites from step 2 in real code (the feature that needs the component, a story, or the matrix page) and run the project's type check. They compile unchanged from what step 2 wrote; if the contract changed while building, update step 2's call sites and say why in the final reply.

For a Refactor, every existing call site compiles too. List any that had to change.

## 2. The matrix

Render every combination a caller can produce:

- each variant × each size (skip combinations the types forbid)
- each state: default, hover, focus-visible, active, disabled, loading, invalid, open, selected, empty, and with long content (a label three times longer than expected, a number with many digits)
- each theme the product ships

Where it lives:

- **Storybook exists:** write or update the component's stories so the matrix is one story per variant group, plus one per state that needs interaction. Stories stay; they are the component's documentation.
- **No Storybook:** a temporary page in the dev server that renders the whole matrix as a grid with labels. Remove it, and any route registration, when the checks pass.

Force states that need interaction with the browser tool (hover, focus, open), or by rendering the component with the matching data attribute or prop where it has one.

Capture the matrix at 390px and 1440px into `.design-review/<component>/`. Open every capture and look for:

- text that overflows, truncates without an ellipsis, or wraps badly
- states that look identical (hover the same as default, disabled the same as enabled)
- a visible focus ring on every focusable part
- colors outside the token roles (a stock blue, a raw gray)
- alignment of icons and text, and consistent heights across sizes
- every theme finished: no part left in the light theme's colors

## 3. The keyboard walk

In a real browser, use only the keyboard. Follow the keyboard map from step 5, key by key:

- Tab reaches every interactive part in a sensible order, and nothing that isn't interactive
- every key in the map does what the map says
- focus lands where the map says on open, close and removal, and never disappears into the page
- Escape and outside clicks behave as the widget's contract says (`behavior.md`)

Record each key and its result in a table. Every row must pass.

## 4. The accessibility tree

Read the accessibility tree for the component in each main state: the browser tool's accessibility view, or Playwright's `ariaSnapshot()` on the component's locator. Confirm:

- each part has the expected role (`button`, `dialog`, `tab`, `option`…)
- each part has a meaningful accessible name; no "button" without a name, no icon names like "chevron"
- state is exposed: `expanded`, `selected`, `checked`, `disabled`, `invalid`
- form controls are labelled, and errors are attached as descriptions

## 5. Clean-up

- The temporary matrix page is removed (when there's no Storybook).
- No `console` errors or React warnings during any of the checks (key warnings, controlled/uncontrolled switches, hydration mismatches).

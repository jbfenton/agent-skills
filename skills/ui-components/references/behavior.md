# Behavior and keyboard contracts

## Native elements first

A native element brings its role, keyboard support and focus behavior for free:

| Need | Element |
|---|---|
| An action | `<button type="button">` |
| Navigation | `<a href>` |
| Text, numbers, dates, choices | `<input>`, `<textarea>`, `<select>` |
| A modal dialog | `<dialog>` opened with `showModal()` |
| Show/hide a section | `<details>` and `<summary>` |
| A non-modal popup | an element with the `popover` attribute |

A clickable `div` needs a role, a tab stop, Enter and Space handling and a focus style before it equals a button. Use the button.

## Headless libraries

When the project has one, build every known widget on it. It handles focus, keyboard, ARIA and edge cases such as scroll locking and portals.

When the project has none and the component is a dialog, menu, popover, combobox, listbox or tooltip, propose adding one and ask first:

- **Radix Primitives** or **Base UI**: unstyled, pair naturally with Tailwind and shadcn-style code.
- **React Aria**: the most thorough accessibility and internationalization coverage; more verbose.

If the user declines, build to the contracts below.

## Widget contracts

For each widget: the roles, the keys, and where focus goes. "Trigger" is the element that opens it.

### Dialog (modal)

- `<dialog>` with `showModal()`, or `role="dialog"` and `aria-modal="true"`. Named by its title (`aria-labelledby`).
- On open: focus moves inside, to the first field, the least destructive action, or the dialog itself when its content is long.
- Tab and Shift+Tab cycle within the dialog; the page behind is inert.
- Escape closes. On close, focus returns to the trigger, or to a sensible place if the trigger is gone.

### Menu (menu button)

- Trigger: a button with `aria-haspopup="menu"` and `aria-expanded`. The menu has `role="menu"`; items have `role="menuitem"` (or `menuitemcheckbox`, `menuitemradio`).
- Enter, Space or ArrowDown on the trigger opens it and focuses the first item; ArrowUp opens it and focuses the last.
- In the menu: ArrowUp/ArrowDown move between items, Home/End jump to the ends, typing a letter moves to the next item starting with it.
- Enter or Space activates the item and closes the menu. Escape closes it and returns focus to the trigger. Tab closes it and moves on.
- Only use a menu for actions. A list of links is navigation: a list of `<a>` elements.

### Popover (non-modal)

- Trigger with `aria-expanded` and `aria-controls`.
- Focus may move into it on open when it holds controls. Escape closes it and returns focus to the trigger; a click outside closes it.
- Tab can leave it; the page stays usable.

### Tabs

- `role="tablist"` holding `role="tab"` elements, each with `aria-selected` and `aria-controls` pointing at its `role="tabpanel"`.
- Only the selected tab is in the tab order. ArrowLeft/ArrowRight move between tabs (ArrowUp/ArrowDown for vertical tabs), Home/End jump to the ends.
- Selection follows focus, unless showing a panel is slow; then Enter or Space selects.
- Tab from the tab list moves into the panel. Give the panel `tabindex="0"` when it has nothing focusable.

### Combobox

- An input with `role="combobox"`, `aria-expanded`, `aria-controls` pointing at a `role="listbox"`, and `aria-activedescendant` naming the highlighted option.
- Focus stays in the input throughout. ArrowDown opens the list and moves the highlight; ArrowUp moves it back.
- Enter picks the highlighted option and closes the list. Escape closes it; a second Escape may clear the input.
- Announce the number of results through a polite live region when it changes.

### Listbox

- `role="listbox"` with `role="option"` children carrying `aria-selected`.
- ArrowUp/ArrowDown move, Home/End jump, typing moves to a matching option.
- Multi-select: Space toggles the focused option; set `aria-multiselectable="true"`.

### Tooltip

- `role="tooltip"`, connected to its trigger with `aria-describedby`.
- Appears on hover and on keyboard focus, after a short delay; Escape hides it.
- Holds text only. Anything interactive belongs in a popover. Never put essential information only in a tooltip, since touch users can't hover.

### Disclosure

- `<details>`/`<summary>`, or a button with `aria-expanded` and `aria-controls`.
- Enter or Space toggles. Focus stays on the button.

## Names, labels and announcements

- Every interactive part has an accessible name: visible text, `aria-label` for icon-only controls, or `aria-labelledby`.
- Every form control has a visible `<label>`. Errors are connected with `aria-describedby`, and the control gets `aria-invalid="true"`.
- Results of async actions (saved, failed, 12 results) are announced through a live region (`role="status"` for polite, `role="alert"` for urgent), which exists in the page before the message is written into it.
- Disabled controls that should stay discoverable use `aria-disabled="true"` and ignore activation, instead of `disabled`, which removes them from the tab order.
- Focus is always visible, using the `focus-ring` role from the tokens.

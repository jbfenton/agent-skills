# Widgets, live regions and structure

These failures are common, scanners miss most of them, and they only show up in the accessibility tree or with a keyboard. Check every item that applies to the page. The full keyboard contracts for each widget are in `jbf-ui-components`' `behavior.md`; the reference for each pattern is the WAI-ARIA Authoring Practices Guide.

## Widget state

- **Current location:** the active navigation link, breadcrumb item or step carries `aria-current` (`page`, `step` or `true`), not only a different style. (1.3.1)
- **Menu buttons:** the button that opens a menu has `aria-expanded` that flips with the menu, and `aria-haspopup="menu"` when the popup really is a `role="menu"`. If `aria-haspopup` is present, its value matches what opens. A dialog trigger without `aria-haspopup` is fine. (4.1.2)
- **Expanded on plain links:** a link that only goes somewhere has no `aria-expanded`. Only controls that show and hide content carry it. (4.1.2)
- **Dialogs:** `role="dialog"` (or native `<dialog>`) has a name through `aria-labelledby` or `aria-label`. Modal dialogs make the rest of the page inert, take focus on open, and return it on close. (4.1.2, 2.4.3)
- **Toggle buttons:** a button that toggles uses `aria-pressed`, and its name stays the same when pressed ("Mute", not "Mute" then "Unmute" with `aria-pressed` as well). (4.1.2)
- **Disclosure:** the trigger is a `button` with `aria-expanded`; `aria-controls` is optional.

## Tabs

- `role="tablist"` contains `role="tab"` elements; each tab names its panel's `id` in `aria-controls`, and each `role="tabpanel"` is labelled by its tab through `aria-labelledby`. The selected tab has `aria-selected="true"`. (4.1.2)
- The tab list is one Tab stop: the selected tab has `tabindex="0"`, the rest `-1`. Arrow keys move between tabs; Home and End go to the ends. (2.1.1, 2.4.3)
- Tab from the tab list goes into the panel (or the panel itself is focusable when it starts with no focusable content).
- When tabs only change on Enter or Space (manual activation), focus returns to the selected tab's stop when focus leaves the list.

## Combobox (text input with suggestions)

- The input has `role="combobox"`, an `aria-expanded` that matches whether the list shows, and an `aria-controls` that names the list's `id`. (4.1.2)
- The list has `role="listbox"` and a name; each suggestion is `role="option"`. Focus never leaves the input: arrow keys change which option is highlighted, and the input's `aria-activedescendant` names that option's `id`. (4.1.2)
- Only the input is in the Tab order. Options are non-focusable elements; a popup toggle button has `tabindex="-1"`. Clicking an option keeps focus in the input.
- Grouped suggestions use `role="group"` with a name, not headings, which aren't allowed inside a listbox. (1.3.1)
- The order arrow keys move through matches the visible order. (2.4.3)

## Live regions and dynamic content

- **Toasts and status messages:** render the `role="status"` (polite) or `role="alert"` (urgent) container first, with nothing in it, and write the message into it later. A region inserted together with its message is often not read. `role="alert"` inserted with content is usually read, but an existing container is more reliable. (4.1.3)
- **Toasts in dialogs:** a toast built as `role="alertdialog"` with a focus trap only works if it takes focus; otherwise it's announced as nothing.
- **Result counts:** when a count is shown ("12 results"), it's in a status region. A list updating without a count isn't a failure, but recommend adding one. (4.1.3)
- **Badge counts:** the current count reaches assistive technology, through the control's name ("Inbox, 3 unread") or `aria-describedby`.
- **Loading:** a region being replaced sets `aria-busy="true"` while loading, or the loading state is announced through a status region.

## Structure and focus

- **Real headings:** text styled as a heading is an `h1`–`h6` at the right level, or `role="heading"` with `aria-level`. (1.3.1)
- **Hidden but focusable:** `aria-hidden="true"` doesn't remove focusable children from the Tab order. Closed drawers and off-screen panels use `inert`, `hidden` or `display: none`. Positive `tabindex` is never the fix. (2.4.3, 4.1.2)
- **Clipped focus:** a focus style that exists in the CSS but is cut off by an ancestor's `overflow: hidden` fails. Check it on screen. (2.4.7)
- **Decoration inside widgets:** dividers, chevrons and decorative icons inside a list, menu or listbox are hidden from assistive technology, or they get counted as items. Decorative `<img alt="">`, CSS backgrounds and `aria-hidden` SVGs are all fine. (1.1.1)
- **Repeated control names:** an "Edit" or "Add to cart" button repeated per row or card includes the item ("Edit Invoice 1042"), and the name still contains the visible label, preferably at the start. Not a WCAG failure on its own; report it as moderate. (2.5.3 governs the label part)
- **Reordered layout:** CSS `order`, `flex-direction: row-reverse` or grid placement that makes Tab or arrow order contradict what's seen. Fix the DOM order, not the `tabindex`. (2.4.3, 1.3.2)

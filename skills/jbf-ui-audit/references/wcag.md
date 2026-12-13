# WCAG 2.2 A and AA, by what to check

The criteria grouped by the walk that checks them, with the usual failure. The number and name go in every finding. AAA criteria are out of scope unless the user asks. 4.1.1 Parsing is obsolete in 2.2 and never reported.

The authority is the W3C's "Understanding WCAG 2.2" page for each criterion; read it when a case is borderline.

## Text alternatives and media

| Criterion | Level | Usual failure |
|---|---|---|
| 1.1.1 Non-text Content | A | Icon-only buttons with no name; informative images with empty or filename `alt`; decorative images announced |
| 1.2.1 Audio-only and Video-only (Prerecorded) | A | Podcast with no transcript |
| 1.2.2 Captions (Prerecorded) | A | Video with no captions, or auto-captions never corrected |
| 1.2.3 Audio Description or Media Alternative | A | Demo video whose steps are only shown, never said |
| 1.2.4 Captions (Live) | AA | Live stream without captions |
| 1.2.5 Audio Description (Prerecorded) | AA | As 1.2.3, with no text alternative allowed |
| 1.4.2 Audio Control | A | Autoplaying sound with no way to stop it |

## Structure and meaning

| Criterion | Level | Usual failure |
|---|---|---|
| 1.3.1 Info and Relationships | A | Visual headings that aren't headings; tables without header cells; groups of radios without a `fieldset` and `legend`; current page shown only by style |
| 1.3.2 Meaningful Sequence | A | DOM order differs from visual order in a way that changes meaning |
| 1.3.3 Sensory Characteristics | A | "Click the green button on the right" |
| 1.3.4 Orientation | AA | Content locked to portrait or landscape |
| 1.3.5 Identify Input Purpose | AA | Name, email, address and payment fields without `autocomplete` |
| 2.4.2 Page Titled | A | Every page titled the same, or the title not updating in a single-page app |
| 2.4.5 Multiple Ways | AA | A page reachable only through one path, with no search, sitemap or navigation to it |
| 2.4.6 Headings and Labels | AA | Headings or labels that don't describe their section or field |
| 3.1.1 Language of Page | A | No `lang` on `<html>` |
| 3.1.2 Language of Parts | AA | A quote in another language without its own `lang` |

## Seeing

| Criterion | Level | Usual failure |
|---|---|---|
| 1.4.1 Use of Color | A | Links in text distinguished only by color; errors shown only in red |
| 1.4.3 Contrast (Minimum) | AA | Gray secondary text, placeholder text, text on brand color or photos |
| 1.4.4 Resize Text | AA | Text sized only in viewport units, which zoom can't enlarge; boxes with fixed heights that clip text at 200% |
| 1.4.5 Images of Text | AA | Headings or buttons rendered as images |
| 1.4.10 Reflow | AA | Sideways scrolling at 320px |
| 1.4.11 Non-text Contrast | AA | Pale input borders, faint focus rings, low-contrast icons and toggle states |
| 1.4.12 Text Spacing | AA | Fixed-height boxes that clip text when spacing grows |
| 1.4.13 Content on Hover or Focus | AA | Tooltips that vanish when hovered, or can't be dismissed with Escape |

## Keyboard and focus

| Criterion | Level | Usual failure |
|---|---|---|
| 2.1.1 Keyboard | A | Clickable `div`s; custom dropdowns that ignore arrow keys; hover-only menus |
| 2.1.2 No Keyboard Trap | A | Embedded players or editors that keep focus |
| 2.1.4 Character Key Shortcuts | A | Single-letter shortcuts that can't be turned off or remapped |
| 2.4.1 Bypass Blocks | A | No skip link or landmarks on pages with repeated navigation |
| 2.4.3 Focus Order | A | Focus jumping around; focus reaching hidden content; dialogs not taking focus |
| 2.4.4 Link Purpose (In Context) | A | "Read more" and "Click here" with no context |
| 2.4.7 Focus Visible | AA | `outline: none` with no replacement |
| 2.4.11 Focus Not Obscured (Minimum) | AA | Sticky header or cookie banner covering the focused element |
| 3.2.1 On Focus | A | Focusing a field opens a new window or submits |
| 3.2.2 On Input | A | Choosing from a select navigates away without warning |
| 3.2.3 Consistent Navigation | AA | Navigation in a different order on different pages |
| 3.2.4 Consistent Identification | AA | The same function labelled differently in different places |
| 3.2.6 Consistent Help | A | Help links in a different place on different pages |

## Pointer and motion

| Criterion | Level | Usual failure |
|---|---|---|
| 2.5.1 Pointer Gestures | A | Pinch or swipe with no button alternative |
| 2.5.2 Pointer Cancellation | A | Actions on `mousedown` or `pointerdown` |
| 2.5.3 Label in Name | A | `aria-label="Submit form"` on a button that says "Send" |
| 2.5.4 Motion Actuation | A | Shake-to-undo with no button alternative |
| 2.5.7 Dragging Movements | AA | Sortable lists or sliders that only work by dragging |
| 2.5.8 Target Size (Minimum) | AA | Small icon buttons packed together |
| 2.2.1 Timing Adjustable | A | Sessions that expire without warning or extension |
| 2.2.2 Pause, Stop, Hide | A | Carousels and animated banners that can't be paused |
| 2.3.1 Three Flashes or Below Threshold | A | Flashing content |

## Forms and errors

| Criterion | Level | Usual failure |
|---|---|---|
| 3.3.1 Error Identification | A | Errors shown only as a red border |
| 3.3.2 Labels or Instructions | A | Placeholder used as the only label |
| 3.3.3 Error Suggestion | AA | "Invalid input" with no hint of what's valid |
| 3.3.4 Error Prevention (Legal, Financial, Data) | AA | Payment or deletion with no review or undo |
| 3.3.7 Redundant Entry | A | Shipping address asked again for billing with no "same as" option |
| 3.3.8 Accessible Authentication (Minimum) | AA | Paste or password managers blocked; typing distorted text or a code that can't be pasted, with no other way in. Object-recognition puzzles ("select the bicycles") are allowed at AA |

## Assistive technology

| Criterion | Level | Usual failure |
|---|---|---|
| 4.1.2 Name, Role, Value | A | Custom controls with no role, name or state; `aria-expanded` never updated |
| 4.1.3 Status Messages | AA | Toasts, result counts and "saved" messages not announced |

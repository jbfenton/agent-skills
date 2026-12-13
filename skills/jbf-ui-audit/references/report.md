# The report

The report is for someone who wasn't there: a developer fixing it, a manager deciding what ships, or the user's client. Every finding stands on its own.

## Severity

Rate what happens to a person on this page, not the rule in general.

| Severity | Meaning | Examples |
|---|---|---|
| **Blocker** | Some users can't complete a core task | Checkout button unreachable by keyboard; sign-in form with no labels; a modal that traps focus |
| **Serious** | The task is possible but very hard, or a core page fails an AA criterion | Body text at 3:1; errors not announced; focus invisible on the main navigation |
| **Moderate** | Friction or confusion, or an AA failure off the main path | Skipped heading levels; repeated "Edit" buttons with identical names; a missing `autocomplete` |
| **Minor** | Polish, best practice, or interface rules with little effect | Missing `theme-color`; `transition: all`; a decorative icon not hidden |

A WCAG failure on the main path of the product (sign-up, sign-in, checkout, the core task) is at least serious. Interface rules keep their own rating wherever they appear.

## A finding

```markdown
### 3. Error messages aren't announced or connected to their fields — Serious

- **Rule:** WCAG 3.3.1 Error Identification (A), 4.1.3 Status Messages (AA)
- **Where:** /signup, /settings/profile
  - src/components/form/Field.tsx:41
  - src/app/signup/page.tsx:88
- **What happens:** after submitting with an empty email, the field turns red and a message appears below it, but a screen reader says nothing, and the message isn't read when the field gets focus.
- **Evidence:** the accessibility tree shows the input with no description and no invalid state; `.design-review/audit/signup-error.png`.
- **Fix:** connect the message with `aria-describedby`, set `aria-invalid="true"`, and move focus to the first invalid field on submit.
- **Owner:** `jbf-ui-components` (`behavior.md`, names, labels and announcements)
- **Status:** open
```

One finding per cause. When the same component causes the problem on ten pages, it's one finding with ten locations, and fixing the component fixes all of them.

## The file

`.design-review/audit/report.md`, in this order:

1. **Scope:** the target standard, the branch, the pages and states checked, the widths, themes and browsers, and the date.
2. **Summary table:**

   | # | Finding | Severity | Rule | Locations | Owner | Status |
   |---|---|---|---|---|---|---|

3. **Findings**, most severe first, in the format above.
4. **Not checked:** each check that wasn't done and why (no browser, a state that couldn't be reached, screen-reader output pending).
5. **Passed:** one line per walk that found nothing, so the reader knows it was done.

Status is `open`, `fixed` (with the re-check that passed), or `won't fix` (with the user's reason).

## Wording

- Describe what a person experiences, then the technical cause.
- Say what was observed, never "may" or "might" for something that was checked. Unchecked things go in "Not checked".
- Never state that the product is accessible or compliant. The report says what was checked against which standard, and what was found.

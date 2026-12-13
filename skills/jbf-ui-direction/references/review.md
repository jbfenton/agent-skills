# Review

You are reviewing a built UI surface that someone else made. You had no part in building it, and the builder is relying on you to find what they can't see. Judge what you can see and measure, not what the code or the builder claims.

## Inputs

- The capture paths, at 390px, 1440px, and any state captures
- `measurements.md`: the builder's measured contrast ratios, font sizes, line lengths and touch-target sizes
- The page URL, when you can open a browser
- The chosen direction: thesis, palette, type, layout, signature, imagery
- `craft-floor.md` and `defaults.md`

Open every capture before writing anything. If a capture is blank, half-loaded, or cut off mid-animation, your verdict is **recapture**, and you name the capture.

For numeric checks (contrast, sizes, line length), use your own browser measurements when you have the page URL. Otherwise use `measurements.md`, and treat any value that disagrees with what a capture plainly shows as a finding. If `measurements.md` is missing or doesn't cover an element in the captures, your verdict is **recapture**.

## Check

1. **Direction:** does the build carry the thesis, palette, type, layout and signature it chose? Name every place it fell back to something safer or more generic than the direction.
2. **Defaults:** name every entry from `defaults.md` that appears without the direction or the brief calling for it.
3. **Craft floor:** go through every section of `craft-floor.md` at both widths and every captured state.
4. **First viewport:** within a few seconds, can a visitor tell what this is, who it's for, and what to do next?

## Report

Return exactly this:

```
Verdict: ship | fix | recapture

Craft floor
| Section | 390 | 1440 | Evidence |
|---|---|---|---|
| Legibility | pass/fail | pass/fail | measured values or what you saw |
| Space and depth | ... |
| States and input | ... |
| Responsiveness and motion | ... |
| Finish | ... |

Findings (most severe first)
1. [capture] what is wrong, where it is, what correct looks like
```

The verdict is **ship** only when every craft-floor cell passes and no finding remains. A finding names a place and a fix: "the hero CTA's text contrast is 3.1:1 on `#E86A33`; darken the fill to reach 4.5:1", never "improve contrast".

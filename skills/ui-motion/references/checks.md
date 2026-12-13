# Motion checks

Motion can't be judged from code or from a single screenshot. Run every check in a real browser against the dev server, and record each result. Captures go in `.design-review/motion/<row>/`.

## 1. Frames

For each row of the motion plan, capture the motion at its start, middle and end.

Trigger the motion and freeze it in the same script, since a short transition is over before a second tool call arrives:

```js
// click `selector`, wait for animations to start, freeze them all at `t` ms
(async (selector, t) => {
  const before = new Set(document.getAnimations());   // ignore spinners and loops already running
  const started = () => document.getAnimations().filter(a => !before.has(a));
  document.querySelector(selector).click();
  for (let i = 0; i < 30 && !started().length; i++) {
    await new Promise(r => requestAnimationFrame(r));
  }
  const running = started();
  running.forEach(a => { a.pause(); a.currentTime = t; });
  return running.length;   // 0 means nothing was caught: check the trigger
})('#open-filters', 120)
```

Capture, then release with `document.getAnimations().forEach(a => a.play())`, which lets each one run to its end. For hover, focus or keyboard triggers, replace the click with the matching event or the browser tool's action plus the same wait-and-freeze loop.

This works for CSS transitions, CSS animations, view transitions (their pseudo-elements are included) and the Web Animations API. Libraries that animate through JavaScript each frame (some springs) don't show up there; for those, slow the library globally if it supports it, or record a video.

To capture several frames, reset to the resting state and run the script once per frame, with `t` at 0, half the duration and the full duration. If the browser tool can record a GIF or video, record each motion at normal speed too.

Open every frame and look for:

- the motion starting from where its cause is, and moving in the planned direction
- nothing else moving with it (a page cross-fade under a shared element, a header sliding with the page)
- no blank or flashing frame between start and end
- the end frame identical to the resting state with motion off

## 2. Performance

Record a performance trace while the heaviest motion runs, with 4× CPU throttling.

- No long animation frames (over 50ms) during the motion, and no dropped frames in the frames track.
- No layout or paint on every frame: purple and green bars repeating through the animation mean a layout or paint property is animating.
- For scroll effects, scroll through them in the trace.

Record the result in `.design-review/motion/trace.md`: the motion, the throttling, and the longest frame.

## 3. Reduced motion

Emulate `prefers-reduced-motion: reduce` (DevTools rendering panel, or the browser tool's emulation), trigger every row again, and capture its middle frame. Compare with the plan's last column: movement gone, meaningful fades kept, spinners still running, and every state reachable.

## 4. Interruption

Trigger each motion and, half way, trigger the opposite (close a panel while it opens, hover off mid-hover, click the next tab mid-slide). The motion reverses or retargets from where it is, without jumping to an end state first or queueing. Then trigger it five times quickly: it ends in the right state.

## 5. Focus and navigation

- Keyboard: open and close each animated panel, menu and dialog with the keyboard. Focus moves into it on open and back to the trigger on close, and the user can act before the animation finishes.
- Clicks during the motion: click a control while a transition runs. It responds, or the motion is short enough (under about 300ms) that the delay isn't felt.
- Route transitions: navigate forward, then use the browser's back button. The page is correct even though back doesn't animate, and scroll position is restored.

## 6. Without the animation

For server-rendered pages, disable JavaScript and reload. For apps that render in the browser, block only the animation library's script (or the module that starts the reveal) instead. Either way, all content is visible and nothing waits at `opacity: 0`.

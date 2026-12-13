# Motion and gestures

The purpose rules, timing and reduced-motion policy come from `jbf-ui-motion`'s `purpose.md`. This file is how to build them in React Native.

## Where animation runs

React Native has a JavaScript thread and a UI thread. Animation driven from React state re-renders on the JS thread and stutters whenever it's busy. Reanimated runs animations and gesture handlers on the UI thread.

- Reanimated 4 needs the New Architecture and the separate `react-native-worklets` package: `npx expo install react-native-reanimated react-native-worklets`. Projects on Reanimated 3 keep its APIs; check `package.json` before writing.
- Animate `transform` and `opacity`. Animating `width`, `height`, `top` or margins runs layout every frame; use `transform: [{ scale }]` or a layout animation instead.
- Values derived from an animated value use `useDerivedValue`, not React state.

## Reanimated basics

```tsx
const pressed = useSharedValue(0);
const style = useAnimatedStyle(() => ({
  transform: [{ scale: 1 - pressed.value * 0.04 }],
}));
// on press in:  pressed.value = withTiming(1, { duration: theme.duration.fast });
// on press out: pressed.value = withTiming(0, { duration: theme.duration.fast });
<Animated.View style={style} />
```

- Durations come from the theme's motion tokens. `withSpring` suits motion the user drags or flings.
- Entering and exiting elements: layout animations (`entering`, `exiting`, `layout` props with `FadeIn`, `FadeOut`, `LinearTransition`).
- Reanimated 4 also offers CSS-style animations and transitions as style properties. Read the installed version's docs for their names before using them; they suit state-to-state changes, while shared values suit gestures.
- With the React Compiler, read and write shared values through `.get()` and `.set()` rather than `.value`, so the compiler doesn't treat them as plain objects. Check the installed version supports this.

## Gestures

Use Gesture Handler for anything beyond a tap: swipe, drag, pinch, long press with movement.

- **Gesture Handler 3** has hook-based gestures attached with `GestureDetector`:

  ```tsx
  const pan = usePanGesture({ onUpdate: e => { offset.value = e.translationX; } });
  <GestureDetector gesture={pan}><Animated.View style={style} /></GestureDetector>
  ```

  Combine with `useSimultaneousGestures`, `useCompetingGestures` or `useExclusiveGestures`. The builder API from v2 (`Gesture.Pan()`) still works in v3 under legacy names.
- **Gesture Handler 2:** `Gesture.Pan()`, `Gesture.Tap()` and the rest with `GestureDetector`.
- Gesture callbacks that update shared values run on the UI thread; call back into React (`runOnJS` in Reanimated 3; Reanimated 4 moves this into `react-native-worklets`, so check its docs for the current name) only for state the UI needs to re-render.
- Every gesture-only action also has a button: swipe-to-delete has a delete action in a menu or edit mode, for screen reader and switch users.

## Presses

- `Pressable` for tappable elements, never the legacy `Touchable*` components. Give it `android_ripple` on Android and an opacity or scale change on iOS.
- Press feedback that animates (a scale on press) uses a shared value, as above, so it responds instantly even when the JS thread is busy.

## Reduced motion

Reanimated exposes the system's reduce-motion setting (a hook, and a per-animation option to follow it); confirm the names in the installed version's docs. Under reduce motion, replace movement with fades or instant changes, following the motion plan's last column. `AccessibilityInfo.isReduceMotionEnabled()` from React Native works without Reanimated.

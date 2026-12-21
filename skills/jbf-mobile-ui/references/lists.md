# Lists

A list that maps items inside a `ScrollView` mounts every item at once. Use a virtualized list for any list that can grow past a screenful: FlashList (v2 on the New Architecture), LegendList, or `FlatList` when the project uses nothing else.

## FlashList 2

```tsx
import { FlashList } from '@shopify/flash-list';

<FlashList
  data={orders}
  keyExtractor={order => order.id}
  renderItem={renderOrder}
  getItemType={item => item.kind}          // 'header' | 'order' | 'ad'
/>
```

- `estimatedItemSize` is no longer used in v2; remove it when upgrading.
- Items are recycled: a component instance is reused for another item. Local state inside an item carries over to the next item unless it's keyed or reset. Keep item state in the data, not in `useState` inside the item.
- Different layouts go through `getItemType`, so items only recycle into items of the same shape.

## Item rendering

- **Small items.** The item component receives the fields it shows, already formatted, not a whole record it then processes. Expensive work (sorting, formatting, date math) happens once, before the list, in `useMemo` or in the data layer.
- **Stable props.** No inline objects, arrays or arrow functions as item props: they change identity every render and defeat memoization. Define `renderItem` outside the component or with `useCallback`, pass IDs and one shared handler (`onPress(id)`), and hoist style objects into `StyleSheet.create`.
- **Memoized items.** Wrap item components in `memo` when the React Compiler isn't in use. With the compiler, keep props primitive and stable so its memoization works.
- **Images.** Use `expo-image` (or the project's image component) with a fixed size, a placeholder, and a source sized for the item, not the full-resolution original. Set `recyclingKey` to the item's ID so a recycled cell doesn't flash the previous image.
- **Animation inside items.** A recycled item isn't remounted, so `entering` and `exiting` layout animations don't run (or run on the wrong item). Animate list changes with the list's own support, or key the animated part by the item's ID; check them in the scroll test.

## Scroll state

- Never put the scroll position in React state; it re-renders on every frame. Use a Reanimated scroll handler and shared value for scroll-driven UI, or a ref when only the last value matters.
- Pull to refresh: `refreshing` and `onRefresh` on the list.
- Infinite loading: `onEndReached` with a threshold, a footer spinner, and a guard against duplicate requests (the data library usually provides one).

## Sections and grids

- Sticky headers: `stickyHeaderIndices`, or a `SectionList` when the project uses FlatList.
- Grids: `numColumns`, with item widths computed from the window width and the gaps.

## Checking

Scroll the longest realistic list fast, on a release-like build, with the performance monitor on (`checks.md`). Blank areas while scrolling, dropped frames on the UI or JS thread, or images flashing mean an item is doing too much or recycling wrongly.

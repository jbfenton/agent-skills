# Platform conventions

One brand look on both platforms; each platform's behaviour where its users have habits. Branch with `Platform.OS` or `Platform.select`, or `.ios.tsx` and `.android.tsx` files when a component differs a lot.

| Area | iOS | Android |
|---|---|---|
| Back | Swipe from the left edge and the header's back button; no system back button | The system back gesture or button, which must always work (close the sheet, then the screen) |
| Header | Centered title; large collapsing title on top-level list screens | Title aligned to the start; no large title |
| Tabs | Bottom tab bar; tapping the active tab scrolls to top and pops to the root | Bottom navigation bar; same tap-to-top habit |
| Menus | Context menus on long press, with previews; pull-down menus from buttons | Dropdown menus anchored to the button; long press is less expected |
| Sheets and dialogs | Sheets with detents and a grabber; action sheets for choices | Bottom sheets and Material dialogs |
| Pickers | The native wheel or inline date and time picker | The native Material date and time dialogs |
| Switches and checkboxes | Switch for settings | Switch for settings; checkbox in lists and forms |
| Touch targets | 44×44pt minimum | 48×48dp minimum |
| Haptics | Light impact on selection and confirmation; success and error notifications | Sparser; use the system's standard feedback |
| Type | San Francisco and Dynamic Type sizes | Roboto (or the device font) and the font scale setting |
| Edges | Notch, Dynamic Island and home indicator | Edge-to-edge drawing on recent Android, with system bars over content |
| Press feedback | Opacity or highlight change | Ripple (`android_ripple` on `Pressable`) |

Rules:

- Native components get each platform's behaviour for free: native stack, native tabs, native menus, native date pickers, `Switch`. Build custom versions only for something the platform doesn't have.
- Keep icons, color, spacing and type scale the same on both; let structure and behaviour differ.
- Tablets and foldables: the layout adapts to the window size with `useWindowDimensions`, not the device type. Wide windows get a list-detail split or a centered column, never a stretched phone layout.
- Expo's `expo-haptics` gives cross-platform haptics; call it for selection changes and confirmed actions only, never on every tap.

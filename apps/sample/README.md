# AppDimens sample

One Flutter app that shows every feature of the AppDimens family.

| Section | Shows | Code |
|---|---|---|
| 1 | `sdp`, `sdpa`, `hdp`, `wdp`; the menu at the top switches the whole page between the 12 strategies | [`demo_routing.dart`](lib/demo_routing.dart) |
| 2 | The 12 strategies side by side on a simulated phone, foldable, tablet or desktop, with rotation, split screen and the user's font size (`ssp` and `sem`) | [`window_simulator_card.dart`](lib/window_simulator_card.dart) |
| 3, 4, 5 | Orientation tokens, facilitators and the `scaledDp` chain | [`main.dart`](lib/main.dart) |
| 6 | `AutoResizeText` and `AutoResizeSquare` | [`main.dart`](lib/main.dart) |
| 7 | Custom strategies in Dart: `define`, presets, formulas, `explain()` | [`custom_strategy_card.dart`](lib/custom_strategy_card.dart) |
| 8 | A custom strategy from JSON that you can edit, with its error messages | [`json_strategy_card.dart`](lib/json_strategy_card.dart) |
| 9 | Physical units: a ruler to calibrate, conversions, radii and text in millimetres | [`units_card.dart`](lib/units_card.dart) |
| 10 | `spaceW`, a literal share of the window | [`main.dart`](lib/main.dart) |
| Button | Speed measurements | [`benchmark_screen.dart`](lib/benchmark_screen.dart) |

Rotate the device or resize the window to see the real page follow it.

## Run

```bash
flutter pub get
flutter run -d chrome      # or an Android device, or -d linux
```

For iOS, macOS or Windows, first add the platform files:
`flutter create --platforms=ios,macos,windows .`

The tests in [`test/`](test) open every section at four window sizes. CI also builds the web version.

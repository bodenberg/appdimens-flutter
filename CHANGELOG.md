# Changelog

All notable changes to the AppDimens Flutter package are documented here.
Format based on Keep a Changelog; versioning aligned with the AppDimens
Dynamic family.

## Latest — in production (`main`)

### Changed — results change slightly
- The window keeps its fraction. A window of 411.43 dp was rounded to 411 dp; now every calculation uses 411.43, as the
  [shared specification](https://github.com/bodenberg/appdimens/blob/main/conformance/SPEC.md#1-inputs) asks. Sizes move by up to 1/600 of the value (0.03 dp in `16.sdp`) and
  `100.spaceW` fills the window exactly.
- `ScreenConfiguration` and `DimenMetrics` have new fields `widthDp`, `heightDp` and `smallestWidthDp` (`double`). `screenWidthDp`,
  `screenHeightDp` and `smallestScreenWidthDp` are still `int`. `ScreenConfiguration.ofWindow(width, height)` builds the snapshot of a live window.

### Fixed — results change
These calls gave a different number from the other AppDimens libraries. The layout of an app that uses them changes on update;
every other name keeps its value.

| Call | Before | Now | If you relied on the old number |
|---|---|---|---|
| `appdimens_percent` with aspect ratio: `psdpa`, `phdpa`, `pwdpa`, `psspa`, their inverter and `ia` forms, `DimenPercent.scaled(x).withAspectRatio()` | multiplied by `1 + k·ln(AR/1.78)`: `16.psdpa` = 21.93 on 411 × 891, 42.65 on 1280 × 800 | additive law, equal to `sdpa`: 22.85 and 40.39 | `16.psdp * AppDimensScope.metricsOrDefault.defaultAspectRatioMultiplier` |
| `DimenPhysicalUnits.toSpFromMm` | pixels ÷ font scale, so too large by the pixel density: 10 mm = 173.2 at density 2.75 | dp ÷ font scale: 63.0 | remove any `/ devicePixelRatio` you added around it |
| `DimenPhysicalUnits.radiusFromCircumference` | half the radius: 100 dp = 7.96 | `dp / 2π`: 15.92 | remove any `* 2` you added around it |
| `AutoResizeText` with a system font size other than 100% | `minSp` and `maxSp` ignored the setting: `maxSp: 28` was drawn at 28 with a 150% font | the bounds follow it, as `sp` does on Android: 42 if it fits the box | wrap it in `MediaQuery.withNoTextScaling` (this ignores an accessibility setting) |
| `ScalingStrategies.loadJson` with `rules` that is not an array | accepted, the rules were ignored | `FormatException` | write `rules` as an array |

### Fixed
- `AutoResizeText` measures with the style it inherits and the text direction, so letter spacing or a wider font from `DefaultTextStyle` no longer overflows the box.
- Strategies JSON nested more than 64 levels is a `FormatException`, as in the other AppDimens libraries.
- A custom formula nested more than 64 levels or with more than 300 operators is a `FormatException`, as on iOS. Extreme ones used to be a `StackOverflowError`.
- `ScalingStrategies.loadJson` reports a wrong type in `version`, `default`, `extends`, a rule `name`, a `device` entry or a breakpoint as a `FormatException` with its path. It used to be a `TypeError`, which `on FormatException` does not catch.
- The publish workflow includes `appdimens_custom`, which `appdimens_bom` depends on.

### Changed
- Sample, benchlab and the package tests import `package:material_ui/material_ui.dart` (Flutter 3.47+ deprecates `package:flutter/material.dart`, which made `flutter analyze` fail on stable 3.50). `material_ui` is a dev dependency of the published packages only, so apps keep the `flutter: >=3.27.0` floor; working on this repository needs Flutter 3.47+.

### Added
- `apps/sample` shows every feature: all strategies side by side on a simulated window, editable custom JSON, physical units, `ssp` against `sem`, `spaceW`. Its `a`, `hdp`, `wdp` and orientation demos now use the chosen strategy; for most strategies they showed another value. CI builds its web version.
- `appdimens_percent`: the `a`, `i` and `ia` forms of `phdpLw`, `phdpPw`, `pwdpLh` and `pwdpPh` (12 names), as in the other satellites.
- Every strategy satellite: text in pixels for all axes, `…hspPx`, `…wspPx`, `…semPx`, `…hemPx` and `…wemPx` (only `…sspPx` existed).
- `appdimens_units`: `toSpFromCm`, `toSpFromInch`, and an optional `xdpi:` on `toSpFromMm`, `radiusFromDiameter` and `radiusFromCircumference`.
- CI runs the 15 976 cases of the AppDimens conformance kit (`scripts/conformance_adapter.py`); all pass.
- **`appdimens_custom`: custom scaling strategies**, a port of Android `appdimens-dynamic-custom`.
  - **Config format:** the same JSON as every AppDimens platform. It covers reference frame, axis, curves (linear, power, logarithmic, interpolated, constant, breakpoints, free-form text expression, function), a per-value text formula, factor/value bounds, aspect ratio, font-scale policy, and rules per device class / screen range / orientation / multi-window.
  - **Composition:** `extend` from built-ins and presets.
  - **Simplest form:** one line of typed Dart with autocomplete — the programmable factor `customScaleStrategy((s) => s.clamp(s.width / 360, 0.85, 1.8))` (runs once per window) and the value formula `scalingFormulaOf((s) => s.base * s.pow(s.sw / 360, 0.8))`; the functions get a `ScreenScope` / `FormulaScope` with the same names as the text language. The same formula as text, for JSON and remote config: `16.cdpFormula('base * pow(sw / 360, 0.8)')` (also `cdpPxFormula`, `cspFormula`, `cspPxFormula`, `context.cdpFormula(16, '…')`), `scalingFormula('…')` (shared per text, or named with `id:`), `ScalingStrategies.formula('…')`. Formulas shaped `base * (…)` are screen-only: the `(…)` part is computed once per window. `explain()` shows the formula.
  - **APIs:** `ScalingStrategy.define`, `ScalingStrategies.loadJson`, `16.cdp` / `16.cdpWith(s)` / `14.csp`, `context.cdp(16)`, `ScalingStrategyScope`, `ScalingStrategyBuilder`, `explain()`.
  - **Packaging:** re-exported by `appdimens_bom` and demoed in `apps/sample`.
  - **Tests:** a cross-platform parity fixture shared with the Kotlin reference engine.

## [3.2.0] — 2026-08-21

Complete rewrite replacing the deprecated 2.x Flutter library with a faithful,
modular port of **AppDimens Dynamic 3.1.9 / AppDimens KMP 1.0.1**.

### Added
- Principal artifact `appdimens_flutter`: common enums, `ScreenConfiguration`,
  `DimenMetrics` snapshot (eager precomputed factors), `DimenCache`
  (snapshot-partitioned, bypass rules identical to Kotlin),
  `DimenScaledEngine`, Scaled families (`sdp/hdp/wdp/ssp/hsp/wsp/sem/hem/wem`
  × `a/i/ia` × inverters × Px twins), facilitators (`Rotate/Mode/Qualifier/
  Screen` + Plain logic-only pairs), `DimenScaled`/`ScaledSp` builders,
  resize math primitives, `AppDimensApp`/`AppDimensScopeBinder`/
  `AppDimensProvider`.
- Twelve strategy satellite packages: percent (+ literal space family),
  power, fluid, auto, diagonal, fill, fit, interpolated, logarithmic,
  perimeter, density — each with memoized default-path factors where the
  Kotlin engine has them.
- `appdimens_resize` (constraint auto-fit widgets + range search) and
  `appdimens_units` (mm/cm/inch).
- `appdimens_bom` meta-package.
- Sample app (`apps/sample`) converted from the KMP/Dynamic sample:
  strategy-routing demo + benchmark dashboard.
- BenchLab app (`apps/benchlab`) converted from the KMP/Dynamic benchlab:
  UI probe, isolate engine probe, legacy passes, resolution parity, reports.
- Generated reference vectors verifying every formula against an independent
  model (tolerance ≤ 1e-6).
- Full documentation set mirroring the Kotlin repos (14 strategy guides,
  mathematics, API conventions, modules, performance).

### Removed
- Deprecated `fx`/`dy` builder API (`AppDimens.fixed/dynamic/fluid`,
  extensions, provider, physical-units of the old line). See MIGRATION.md.

### Changed
- **Principal artifact published as `appdimens_flutter`** — the bare name
  `appdimens` was rejected by pub.dev's naming-similarity policy (conflicts
  with the existing `app_dimen` package). Import path:
  `package:appdimens_flutter/appdimens.dart`. Satellite names are unchanged.
- Published to pub.dev as the 15-package family `^3.2.0`
  ([appdimens_flutter](https://pub.dev/packages/appdimens_flutter),
  [appdimens_bom](https://pub.dev/packages/appdimens_bom), …).

### Performance
- Fast lane: one static read + one multiply (~6.6–8.7 ns on CI VM JIT).
- Monomorphic inline kernels on the dominant getters (`sdp/sdpa/hdp/wdp`,
  `ssp/hsp/wsp` and the `…a` variants): hot call sites no longer funnel
  through shared-kernel dispatch, keeping every stem at the harness noise
  floor (~6.6–6.8 ns).
- Satellites (power, fluid, auto, logarithmic, diagonal, perimeter, fit,
  interpolated, percent) resolve at the same floor as `sdp` after inlining.
- Deduped scope publication: identical `DimenMetrics` snapshots are never
  fired twice, eliminating spurious rebuilds during window changes.
- Naive rebuild-per-call pattern: ~20–27× slower than the fast lane
  (180.9 ns vs ~6.7–8.7 ns median).

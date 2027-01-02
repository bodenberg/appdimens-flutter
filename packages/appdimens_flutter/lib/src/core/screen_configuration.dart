/// Author & Developer: Jean Bodenberg
/// GIT: https://github.com/bodenberg/appdimens
///
/// Library: AppDimens
///
/// Immutable window-configuration snapshot shared by the whole engine.

/// EN: A value snapshot of the current window — the Flutter analog of the
/// Kotlin `ScreenConfiguration`. All fields are inputs that affect a result,
/// so equality can be used as an exact cache-partition key.
///
/// PT: Um snapshot de valores da janela atual — o análogo Flutter do
/// `ScreenConfiguration` em Kotlin. Todos os campos afetam o resultado, de
/// forma que a igualdade pode ser usada como chave exata de partição de cache.
///
/// EN: The `screen*Dp` sizes are whole dp, as Android reports them. A Flutter window has a fraction (411.43 dp): it goes
/// in `exact*Dp`, and every calculation reads it through [widthDp], [heightDp] and [smallestWidthDp].
///
/// PT: Os tamanhos `screen*Dp` são dp inteiros, como no Android. A janela do Flutter tem fração (411.43 dp): ela fica em
/// `exact*Dp`, e todos os cálculos a leem por [widthDp], [heightDp] e [smallestWidthDp].
library;

class ScreenConfiguration {
  static const int orientationUndefined = 0;
  static const int orientationPortrait = 1;
  static const int orientationLandscape = 2;

  /// Current window bounds width in dp (logical pixels).
  final int screenWidthDp;

  /// Current window bounds height in dp.
  final int screenHeightDp;

  /// Smallest historical window width in dp; when unknown/zero it is derived
  /// from [screenWidthDp]/[screenHeightDp].
  final int smallestScreenWidthDp;

  /// Display density in dpi (`devicePixelRatio × 160` by convention).
  final int densityDpi;

  /// Configured system font scale (normalized to a safe value later).
  final double fontScale;

  /// Raw orientation code (0 undefined · 1 portrait · 2 landscape).
  final int orientation;

  /// Raw ui-mode value (see [UiModeType.configValue]).
  final int uiMode;

  /// Window size with its fraction, when the platform gives one.
  final double? exactWidthDp;
  final double? exactHeightDp;
  final double? exactSmallestWidthDp;

  const ScreenConfiguration({
    this.screenWidthDp = 300,
    this.screenHeightDp = 533,
    this.smallestScreenWidthDp = 0,
    this.densityDpi = 160,
    this.fontScale = 1.0,
    this.orientation = orientationUndefined,
    this.uiMode = 0,
    this.exactWidthDp,
    this.exactHeightDp,
    this.exactSmallestWidthDp,
  });

  /// Snapshot of a live window: keeps the fraction of its size.
  factory ScreenConfiguration.ofWindow(
    double widthDp,
    double heightDp, {
    int densityDpi = 160,
    double fontScale = 1.0,
  }) {
    final w = _positive(widthDp);
    final h = _positive(heightDp);
    return ScreenConfiguration(
      screenWidthDp: w.round(),
      screenHeightDp: h.round(),
      densityDpi: densityDpi,
      fontScale: fontScale,
      orientation: h >= w ? orientationPortrait : orientationLandscape,
      exactWidthDp: w,
      exactHeightDp: h,
    );
  }

  /// At least 1 dp, also before the first layout.
  static double _positive(double dp) =>
      dp.isFinite ? dp.clamp(1.0, 1048576.0).toDouble() : 1.0;

  /// Baseline reference configuration (300 × 533 @ 160dpi, font scale 1.0).
  static const ScreenConfiguration baseline = ScreenConfiguration();

  bool get isPortrait => orientation == orientationPortrait;

  bool get isLandscape => orientation == orientationLandscape;

  /// Window width in dp, with its fraction.
  double get widthDp => exactWidthDp ?? screenWidthDp.toDouble();

  /// Window height in dp, with its fraction.
  double get heightDp => exactHeightDp ?? screenHeightDp.toDouble();

  /// Smallest width in dp, with its fraction. Without one: the shorter side of
  /// the window, and finally the 300 dp design baseline.
  double get smallestWidthDp {
    final known = exactSmallestWidthDp ?? smallestScreenWidthDp.toDouble();
    if (known > 0) return known;
    final w = widthDp;
    final h = heightDp;
    final side = w < h ? w : h;
    return side > 0 ? side : 300.0;
  }

  /// Resolves the effective smallest width, falling back to the min dimension
  /// and finally to the 300 dp design baseline.
  int get effectiveSmallestWidthDp {
    if (smallestScreenWidthDp > 0) return smallestScreenWidthDp;
    final minDim =
        screenWidthDp < screenHeightDp ? screenWidthDp : screenHeightDp;
    if (minDim > 0) return minDim;
    return 300;
  }

  @override
  bool operator ==(Object other) {
    return other is ScreenConfiguration &&
        other.screenWidthDp == screenWidthDp &&
        other.screenHeightDp == screenHeightDp &&
        other.smallestScreenWidthDp == smallestScreenWidthDp &&
        other.densityDpi == densityDpi &&
        other.fontScale == fontScale &&
        other.orientation == orientation &&
        other.uiMode == uiMode &&
        other.widthDp == widthDp &&
        other.heightDp == heightDp &&
        other.smallestWidthDp == smallestWidthDp;
  }

  @override
  int get hashCode => Object.hash(
        screenWidthDp,
        screenHeightDp,
        smallestScreenWidthDp,
        densityDpi,
        fontScale,
        orientation,
        uiMode,
        widthDp,
        heightDp,
        smallestWidthDp,
      );

  @override
  String toString() =>
      'ScreenConfiguration($screenWidthDp×$screenHeightDp, sw=$smallestScreenWidthDp, '
      'dpi=$densityDpi, fs=$fontScale, or=$orientation, ui=$uiMode)';
}

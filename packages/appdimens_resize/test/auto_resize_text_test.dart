import 'package:appdimens_flutter/appdimens.dart';
import 'package:appdimens_resize/appdimens_resize.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// The size the text is drawn at, after the system font scale.
Future<double> drawn(
  WidgetTester tester, {
  required TextScaler scaler,
  double width = 2000,
  double height = 500,
  TextStyle? inherited,
  int? maxLines,
}) async {
  // The platform reports the font size to the view too, as a device does.
  tester.platformDispatcher.textScaleFactorTestValue = scaler.scale(10) / 10;
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  await tester.pumpWidget(MediaQuery(
    data: MediaQueryData(size: const Size(411, 891), textScaler: scaler),
    child: AppDimensApp(
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: DefaultTextStyle(
          style: inherited ?? const TextStyle(),
          child: Align(
            child: SizedBox(
              width: width,
              height: height,
              child: AutoResizeText('Headline', maxLines: maxLines, maxSp: 28),
            ),
          ),
        ),
      ),
    ),
  ));
  final text = tester.widget<RichText>(find.byType(RichText));
  return text.textScaler.scale(text.text.style!.fontSize!);
}

void main() {
  testWidgets('sp bounds follow the system font size', (tester) async {
    expect(await drawn(tester, scaler: TextScaler.noScaling),
        moreOrLessEquals(28));
    expect(await drawn(tester, scaler: const TextScaler.linear(1.5)),
        moreOrLessEquals(42));
  });

  testWidgets('a scaled text still fits its box', (tester) async {
    // The test font draws 8 square glyphs: 160 px hold at most 20 px each.
    for (final scale in [1.0, 1.5]) {
      final size = await drawn(tester,
          scaler: TextScaler.linear(scale),
          width: 160,
          height: 60,
          maxLines: 1);
      expect(size, lessThanOrEqualTo(20));
      expect(size, greaterThan(20 - scale - 0.01));
    }
  });

  testWidgets('the inherited style is measured too', (tester) async {
    // 8 glyphs and 8 gaps of 10 px in 240 px leave 20 px for each glyph.
    final size = await drawn(tester,
        scaler: TextScaler.noScaling,
        width: 240,
        height: 60,
        maxLines: 1,
        inherited: const TextStyle(letterSpacing: 10));
    expect(size, lessThanOrEqualTo(20));
  });
}

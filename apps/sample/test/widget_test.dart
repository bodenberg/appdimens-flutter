import 'package:appdimens_bom/appdimens_bom.dart';
import 'package:appdimens_sample/demo_routing.dart';
import 'package:appdimens_sample/json_strategy_card.dart';
import 'package:appdimens_sample/main.dart';
import 'package:appdimens_sample/units_card.dart';
import 'package:appdimens_sample/window_simulator_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<void> pumpSample(WidgetTester tester, Size size) async {
  tester.view.devicePixelRatio = 1.0;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const SampleApp());
  await tester.pumpAndSettle();
}

String textOf(WidgetTester tester, String key) =>
    tester.widget<Text>(find.byKey(Key(key))).data!;

/// Scrolls the page until [text] is built. The list builds lazily.
Future<void> scrollTo(WidgetTester tester, String text) async {
  final position =
      tester.state<ScrollableState>(find.byType(Scrollable).first).position;
  position.jumpTo(0);
  await tester.pump();
  while (find.textContaining(text).evaluate().isEmpty &&
      position.pixels < position.maxScrollExtent) {
    position.jumpTo(
        (position.pixels + 200).clamp(0, position.maxScrollExtent).toDouble());
    await tester.pump();
  }
  expect(find.textContaining(text), findsOneWidget);
}

void main() {
  for (final size in const [
    Size(320, 568),
    Size(390, 844),
    Size(844, 390),
    Size(1280, 800),
  ]) {
    testWidgets('every section renders at $size', (tester) async {
      await pumpSample(tester, size);
      // An overflow or an exception in any section fails the test.
      for (final title in [
        '1. Core',
        '2. All strategies',
        '3. Orientation',
        '4. Facilitators',
        '5. DimenScaled',
        '6. Auto-resize',
        '7. Custom',
        '8. Custom',
        '9. Physical',
        '10. Share',
        'Run Performance',
      ]) {
        await scrollTo(tester, title);
      }
    });
  }

  testWidgets('a window resize updates the values', (tester) async {
    await pumpSample(tester, const Size(300, 844));
    await scrollTo(tester, '60.demoSwDp → 60.0');
    // A const card has to follow the window as well.
    await scrollTo(tester, 'Resolved now: 100.00 dp');
    tester.view.physicalSize = const Size(600, 844);
    await tester.pumpAndSettle();
    // 600 dp matches the qualifier: 150 × 600 / 300.
    await scrollTo(tester, 'Resolved now: 300.00 dp');
    await scrollTo(tester, '60.demoSwDp → 120.0');
  });

  testWidgets('the menu re-routes the page', (tester) async {
    await pumpSample(tester, const Size(600, 844));
    await tester.tap(find.byType(StrategyPicker));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Interpolated').last);
    await tester.pumpAndSettle();
    await scrollTo(tester, '60.demoSwDp → 90.0');
  });

  testWidgets('simulator: device, rotation, split screen and font size',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(
        home: Scaffold(
            body: SingleChildScrollView(
                child:
                    WindowSimulatorCard(strategy: DemoCalcStrategy.scaled)))));
    expect(textOf(tester, 'simulated-window'), contains('411 × 891'));
    await tester.tap(find.text('Landscape'));
    await tester.tap(find.text('Split screen'));
    await tester.pump();
    expect(textOf(tester, 'simulated-window'),
        allOf(contains('445 × 411'), contains('smallest width 411')));

    // ssp grows with the font size, sem is drawn at the same size.
    final sem = textOf(tester, 'sem-preview').split('drawn at ').last;
    final ssp = textOf(tester, 'ssp-preview').split('drawn at ').last;
    expect(ssp, sem);
    await tester.drag(find.byType(Slider), const Offset(1000, 0));
    await tester.pump();
    expect(textOf(tester, 'sem-preview').split('drawn at ').last, sem);
    expect(double.parse(textOf(tester, 'ssp-preview').split('drawn at ').last),
        closeTo(double.parse(sem) * 2, 0.1));
  });

  testWidgets('JSON: a bad document reports the error and changes nothing',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(
        home:
            Scaffold(body: SingleChildScrollView(child: JsonStrategyCard()))));
    final before = textOf(tester, 'json-explain');
    await tester.enterText(
        find.byKey(const Key('json-field')), '{"id":"x","rules":{}}');
    await tester.ensureVisible(find.text('Apply JSON'));
    await tester.tap(find.text('Apply JSON'));
    await tester.pump();
    expect(find.textContaining('rules must be an array'), findsOneWidget);
    expect(textOf(tester, 'json-explain'), before);

    await tester.enterText(
        find.byKey(const Key('json-field')), '{"id":"twice","multiplier":2}');
    await tester.ensureVisible(find.text('Apply JSON'));
    await tester.tap(find.text('Apply JSON'));
    await tester.pump();
    expect(find.textContaining('must be an array'), findsNothing);
    expect(textOf(tester, 'json-explain'), contains('twice'));
  });

  testWidgets('units use the density of the window', (tester) async {
    await tester.pumpWidget(const MaterialApp(
        home: Scaffold(body: SingleChildScrollView(child: UnitsCard()))));
    // 160 dp per inch before calibration, on any density.
    expect(textOf(tester, 'units-text'),
        allOf(contains('10 mm = 63.0 dp'), contains('1 inch = 160.0 dp')));
  });

  test('all 12 strategies: orientation tokens read the axis they name', () {
    for (final landscape in [false, true]) {
      final m = demoMetrics(DemoDevice.phone, landscape: landscape);
      AppDimensScope.withMetrics(m, () {
        for (final s in DemoCalcStrategy.values) {
          final c = s.calls;
          expect(c.swPh(16), landscape ? c.sw(16) : c.h(16), reason: s.name);
          expect(c.swLw(16), landscape ? c.w(16) : c.sw(16), reason: s.name);
          expect(c.hLw(16), landscape ? c.w(16) : c.h(16), reason: s.name);
          expect(c.wLh(16), landscape ? c.h(16) : c.w(16), reason: s.name);
        }
      });
    }
    AppDimensScope.withMetrics(
        demoMetrics(DemoDevice.tablet, split: true),
        () => [
              for (final s in DemoCalcStrategy.values)
                expect(s.calls.swI(16), 16, reason: s.name)
            ]);
  });
}

import 'package:appdimens_flutter/appdimens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// The size of a window is used with its fraction, never cut or rounded
/// (conformance specification, section 1).
void main() {
  tearDown(AppDimensScope.clear);

  testWidgets('the live window keeps its fraction', (tester) async {
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);

    Future<double> width(double physical) async {
      tester.view.physicalSize = Size(physical, 2277);
      await tester.pumpWidget(MaterialApp(
        builder: (context, child) => AppDimensScopeBinder(child: child!),
        home: const SizedBox.shrink(),
      ));
      await tester.pump();
      expect(300.sdp, closeTo(physical / 2.625, 1e-4));
      return AppDimensScope.metrics!.widthDp;
    }

    expect(await width(1080), closeTo(411.428571, 1e-6));
    expect(AppDimensScope.metrics!.screenWidthDp, 411);
    // One physical pixel is another window.
    expect(await width(1081), closeTo(411.809524, 1e-6));
  });

  test('whole sizes need nothing else', () {
    const configuration =
        ScreenConfiguration(screenWidthDp: 392, screenHeightDp: 832);
    expect(configuration.widthDp, 392);
    expect(configuration.smallestWidthDp, 392);
    expect(
        configuration,
        isNot(ScreenConfiguration.ofWindow(392.4, 832,
            densityDpi: configuration.densityDpi)));
  });
}

/// Author & Developer: Jean Bodenberg
/// GIT: https://github.com/bodenberg/appdimens
///
/// Physical units demo (`appdimens_units`): a ruler, conversions and radii.
library;

import 'package:appdimens_bom/appdimens_bom.dart';
import 'package:material_ui/material_ui.dart';

class UnitsCard extends StatefulWidget {
  const UnitsCard({super.key});

  @override
  State<UnitsCard> createState() => _UnitsCardState();
}

class _UnitsCardState extends State<UnitsCard> {
  /// EN Correction of the pixel density. Flutter does not know the real one,
  /// so the ruler is only as good as this calibration.
  /// PT Correção da densidade de pixels, que o Flutter não informa.
  double _calibration = 1;

  @override
  Widget build(BuildContext context) {
    final scope = AppDimensProvider.snapshotOf(context).context;
    final xdpi = scope.dimenMetrics.density * 160 * _calibration;
    final small = TextStyle(fontSize: 12.ssp);
    final millimetre =
        DimenPhysicalUnits.toDpFromMm(1, scope: scope, xdpi: xdpi);
    String f(double v) => v.toStringAsFixed(1);

    return Card(
      child: Padding(
        padding: EdgeInsets.all(16.sdp),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Ruler in mm and cm: hold a real one against it and calibrate',
                style: small),
            SizedBox(height: 8.sdp),
            SizedBox(
              height: 28,
              width: double.infinity,
              child: CustomPaint(
                painter: _RulerPainter(
                    millimetre, Theme.of(context).colorScheme.onSurface),
              ),
            ),
            Slider(
              min: 0.7,
              max: 1.3,
              value: _calibration,
              onChanged: (v) => setState(() => _calibration = v),
            ),
            Text(
              '${xdpi.toStringAsFixed(0)} pixels per inch\n'
              '10 mm = ${f(DimenPhysicalUnits.toDpFromMm(10, scope: scope, xdpi: xdpi))} dp'
              ' = ${f(DimenPhysicalUnits.toPxFromMm(10, scope: scope, xdpi: xdpi))} px\n'
              '1 cm = ${f(DimenPhysicalUnits.toDpFromCm(1, scope: scope, xdpi: xdpi))} dp\n'
              '1 inch = ${f(DimenPhysicalUnits.toDpFromInch(1, scope: scope, xdpi: xdpi))} dp\n'
              'Radius of a 10 mm wide circle = '
              '${f(DimenPhysicalUnits.radiusFromDiameter(10, UnitType.mm, scope: scope, xdpi: xdpi))} dp\n'
              'Radius of a 100 mm circumference = '
              '${f(DimenPhysicalUnits.radiusFromCircumference(100, UnitType.mm, scope: scope, xdpi: xdpi))} dp\n'
              '1 inch = ${1.inchToCm} cm = ${1.inchToMm} mm',
              key: const Key('units-text'),
              style: small,
            ),
            SizedBox(height: 8.sdp),
            Text('Text 4 mm tall (toSpFromMm)',
                style: TextStyle(
                    fontSize: DimenPhysicalUnits.toSpFromMm(4,
                        scope: scope, xdpi: xdpi))),
          ],
        ),
      ),
    );
  }
}

class _RulerPainter extends CustomPainter {
  final double millimetre;
  final Color color;

  _RulerPainter(this.millimetre, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;
    for (var i = 0; i * millimetre + 1 <= size.width; i++) {
      final x = i * millimetre + 0.5;
      final tick = i % 10 == 0 ? 1.0 : (i % 5 == 0 ? 0.7 : 0.4);
      canvas.drawLine(Offset(x, 0), Offset(x, size.height * tick), paint);
    }
  }

  @override
  bool shouldRepaint(_RulerPainter old) =>
      old.millimetre != millimetre || old.color != color;
}

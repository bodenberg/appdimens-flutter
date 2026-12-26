/// Author & Developer: Jean Bodenberg
/// GIT: https://github.com/bodenberg/appdimens
///
/// EN Every strategy side by side on a window you choose: device, rotation,
/// split screen and the user's font size. Nothing here is real hardware: the
/// numbers come from an explicit `DimenMetrics`, which is also how to test
/// sizes without a device.
///
/// PT Todas as estratégias lado a lado em uma janela à sua escolha: aparelho,
/// rotação, tela dividida e tamanho de fonte. Os números vêm de um
/// `DimenMetrics` explícito, que também serve para testar sem aparelho.
library;

import 'package:appdimens_bom/appdimens_bom.dart';
import 'package:material_ui/material_ui.dart';

import 'demo_routing.dart';

enum DemoDevice {
  phone('Phone', 411, 891, 2.625),
  foldable('Foldable', 673, 841, 2.625),
  tablet('Tablet', 800, 1280, 2),
  desktop('Desktop', 1080, 1920, 1);

  const DemoDevice(this.label, this.shortSide, this.longSide, this.density);
  final String label;
  final int shortSide;
  final int longSide;
  final double density;
}

/// The window snapshot the strategies read. In split screen the window has
/// half the width, and the smallest width stays the one of the device.
DimenMetrics demoMetrics(DemoDevice device,
    {bool landscape = false, bool split = false, double fontScale = 1}) {
  final full = landscape ? device.longSide : device.shortSide;
  final width = split ? full ~/ 2 : full;
  final height = landscape ? device.shortSide : device.longSide;
  return DimenMetrics.from(
    ScreenConfiguration(
      screenWidthDp: width,
      screenHeightDp: height,
      smallestScreenWidthDp: device.shortSide,
      densityDpi: (device.density * 160).round(),
      fontScale: fontScale,
      orientation: width > height
          ? ScreenConfiguration.orientationLandscape
          : ScreenConfiguration.orientationPortrait,
    ),
    isInMultiWindowMode: split,
  );
}

class WindowSimulatorCard extends StatefulWidget {
  final DemoCalcStrategy strategy;

  const WindowSimulatorCard({super.key, required this.strategy});

  @override
  State<WindowSimulatorCard> createState() => _WindowSimulatorCardState();
}

class _WindowSimulatorCardState extends State<WindowSimulatorCard> {
  DemoDevice _device = DemoDevice.phone;
  bool _landscape = false;
  bool _split = false;
  double _fontScale = 1;

  @override
  Widget build(BuildContext context) {
    final metrics = demoMetrics(_device,
        landscape: _landscape, split: _split, fontScale: _fontScale);
    final small = TextStyle(fontSize: 12.ssp);
    final bold = small.copyWith(fontWeight: FontWeight.bold);

    return Card(
      child: Padding(
        padding: EdgeInsets.all(16.sdp),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(spacing: 8.sdp, runSpacing: 4.sdp, children: [
              for (final d in DemoDevice.values)
                ChoiceChip(
                  label: Text(d.label),
                  selected: d == _device,
                  onSelected: (_) => setState(() => _device = d),
                ),
              FilterChip(
                label: const Text('Landscape'),
                selected: _landscape,
                onSelected: (v) => setState(() => _landscape = v),
              ),
              FilterChip(
                label: const Text('Split screen'),
                selected: _split,
                onSelected: (v) => setState(() => _split = v),
              ),
            ]),
            Row(children: [
              Text('Font size ${_fontScale.toStringAsFixed(1)}×', style: small),
              Expanded(
                child: Slider(
                  min: 0.8,
                  max: 2,
                  divisions: 12,
                  value: _fontScale,
                  onChanged: (v) => setState(() => _fontScale = v),
                ),
              ),
            ]),
            Text(
              'Window ${metrics.screenWidthDp} × ${metrics.screenHeightDp} dp · '
              'smallest width ${metrics.smallestScreenWidthDp} · '
              'density ${metrics.density}',
              key: const Key('simulated-window'),
              style: small,
            ),
            SizedBox(height: 8.sdp),
            Table(
              defaultVerticalAlignment: TableCellVerticalAlignment.middle,
              columnWidths: const {0: FlexColumnWidth(2)},
              children: [
                TableRow(children: [
                  Text('16 dp in', style: bold),
                  Text('sdp', style: bold),
                  Text('sdpa', style: bold),
                  Text('sdpi', style: bold),
                ]),
                for (final s in DemoCalcStrategy.values)
                  TableRow(
                    decoration: s == widget.strategy
                        ? BoxDecoration(
                            color:
                                Theme.of(context).colorScheme.primaryContainer)
                        : null,
                    children: [
                      Text('${s.label} · ${s.prefix}sdp', style: small),
                      for (final read in [s.calls.sw, s.calls.swA, s.calls.swI])
                        Text(
                          AppDimensScope.withMetrics(metrics, () => read(16))
                              .toStringAsFixed(1),
                          style: small,
                        ),
                    ],
                  ),
              ],
            ),
            SizedBox(height: 4.sdp),
            Text(
              'a = adds the aspect ratio · i = keeps 16 in split screen',
              style: small,
            ),
            SizedBox(height: 12.sdp),
            _TextPreview(
                metrics: metrics,
                strategy: widget.strategy,
                fontScale: _fontScale),
          ],
        ),
      ),
    );
  }
}

/// `ssp` follows the user's font size and `sem` ignores it. Flutter applies
/// the scale when it draws, so both are plain `fontSize` values.
class _TextPreview extends StatelessWidget {
  final DimenMetrics metrics;
  final DemoCalcStrategy strategy;
  final double fontScale;

  const _TextPreview(
      {required this.metrics, required this.strategy, required this.fontScale});

  @override
  Widget build(BuildContext context) {
    final (ssp, sem) = AppDimensScope.withMetrics(
        metrics, () => (strategy.calls.ssp(14), strategy.calls.sem(14)));
    String line(String name, double fontSize) =>
        '14.${strategy.prefix}$name = ${fontSize.toStringAsFixed(1)}, '
        'drawn at ${(fontSize * fontScale).toStringAsFixed(1)}';
    return MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: TextScaler.linear(fontScale)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(line('ssp', ssp),
              key: const Key('ssp-preview'), style: TextStyle(fontSize: ssp)),
          Text(line('sem', sem),
              key: const Key('sem-preview'), style: TextStyle(fontSize: sem)),
        ],
      ),
    );
  }
}

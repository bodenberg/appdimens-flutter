/// Author & Developer: Jean Bodenberg
/// GIT: https://github.com/bodenberg/appdimens
///
/// EN A custom strategy as JSON, the way it would arrive from a server. The
/// same text works in every AppDimens library. Edit it and tap Apply.
/// PT Uma estratégia custom em JSON, como chegaria de um servidor.
library;

import 'package:appdimens_bom/appdimens_bom.dart';
import 'package:material_ui/material_ui.dart';

const String demoJson = '''
{
  "version": 1,
  "strategies": [
    {
      "id": "demoRemote",
      "reference": {"width": 360, "height": 640},
      "curve": {"type": "power", "exponent": 0.8},
      "clamp": {"min": 0.85, "max": 1.6},
      "rules": [
        {
          "name": "large",
          "when": {"smallestWidth": {"min": 600}},
          "set": {"curve": {"type": "logarithmic", "k": 0.4}}
        }
      ]
    }
  ]
}''';

class JsonStrategyCard extends StatefulWidget {
  const JsonStrategyCard({super.key});

  @override
  State<JsonStrategyCard> createState() => _JsonStrategyCardState();
}

class _JsonStrategyCardState extends State<JsonStrategyCard> {
  final _text = TextEditingController(text: demoJson);
  late ScalingStrategy _strategy;
  String? _error;

  @override
  void initState() {
    super.initState();
    _strategy = ScalingStrategies.loadJson(demoJson).values.first;
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _apply() {
    setState(() {
      try {
        final loaded = ScalingStrategies.loadJson(_text.text);
        if (loaded.isEmpty) {
          _error = 'The document has no strategy';
          return;
        }
        _strategy = loaded.values.first;
        _error = null;
      } on FormatException catch (e) {
        // A bad document changes nothing: the last good strategy stays.
        _error = e.message;
      } on ArgumentError catch (e) {
        _error = '${e.message}';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final size = context.cdp(48, _strategy);
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16.sdp),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              key: const Key('json-field'),
              controller: _text,
              // Grows with the text, so it never traps the scroll of the page.
              maxLines: null,
              style: TextStyle(fontSize: 12.ssp, fontFamily: 'monospace'),
              decoration: InputDecoration(
                border: const OutlineInputBorder(),
                errorText: _error,
                errorMaxLines: 4,
              ),
            ),
            SizedBox(height: 8.sdp),
            FilledButton(onPressed: _apply, child: const Text('Apply JSON')),
            SizedBox(height: 8.sdp),
            Text(context.explainScaling(_strategy),
                key: const Key('json-explain'),
                style: TextStyle(fontSize: 12.ssp)),
            SizedBox(height: 8.sdp),
            Container(
                width: size, height: size, color: const Color(0xFF00897B)),
          ],
        ),
      ),
    );
  }
}

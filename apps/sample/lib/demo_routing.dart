/// Author & Developer: Jean Bodenberg
/// GIT: https://github.com/bodenberg/appdimens
///
/// EN The strategy table of the sample: for each of the 12 built-in curves,
/// the real library names behind every demo value. The `demo*` extensions read
/// the strategy chosen in the menu, so one tap re-routes the whole page.
///
/// PT A tabela de estratégias do exemplo: para cada uma das 12 curvas, os
/// nomes reais da biblioteca. As extensões `demo*` leem a estratégia escolhida
/// no menu, então um toque muda a página inteira.
library;

import 'package:appdimens_bom/appdimens_bom.dart';
import 'package:material_ui/material_ui.dart';

typedef DemoRead = double Function(num v);

/// The calls of one strategy that the sample shows.
class DemoCalls {
  /// Smallest width: plain, `a` (aspect ratio) and `i` (ignore split screen).
  final DemoRead sw, swA, swI;

  /// Height and width axes.
  final DemoRead h, w;

  /// Orientation inverters: `sdpPh`, `sdpLw`, `hdpLw`, `wdpLh`.
  final DemoRead swPh, swLw, hLw, wLh;

  /// Text: follows the user's font scale / ignores it.
  final DemoRead ssp, sem;

  final double Function(num v, num rotated) rotate;
  final double Function(num v, num other, UiModeType mode) mode;
  final double Function(num v, num other, DpQualifier type, num from) qualifier;
  final double Function(
      num v, num other, UiModeType mode, DpQualifier type, num from) screen;

  const DemoCalls({
    required this.sw,
    required this.swA,
    required this.swI,
    required this.h,
    required this.w,
    required this.swPh,
    required this.swLw,
    required this.hLw,
    required this.wLh,
    required this.ssp,
    required this.sem,
    required this.rotate,
    required this.mode,
    required this.qualifier,
    required this.screen,
  });
}

enum DemoCalcStrategy {
  scaled('', 'Scaled (default)'),
  percent('p', 'Percent'),
  power('pw', 'Power'),
  fluid('f', 'Fluid'),
  auto('a', 'Auto'),
  logarithmic('log', 'Logarithmic'),
  interpolated('i', 'Interpolated'),
  diagonal('dg', 'Diagonal'),
  perimeter('pr', 'Perimeter'),
  fit('ft', 'Fit (contain)'),
  fill('fl', 'Fill (cover)'),
  density('d', 'Density');

  const DemoCalcStrategy(this.prefix, this.label);

  /// Prefix of the names: `pw` gives `pwsdp`, `pwhdp`, `pwssp`…
  final String prefix;
  final String label;

  DemoCalls get calls => _calls[this]!;
}

final Map<DemoCalcStrategy, DemoCalls> _calls = {
  DemoCalcStrategy.scaled: DemoCalls(
    sw: (v) => v.sdp,
    swA: (v) => v.sdpa,
    swI: (v) => v.sdpi,
    h: (v) => v.hdp,
    w: (v) => v.wdp,
    swPh: (v) => v.sdpPh,
    swLw: (v) => v.sdpLw,
    hLw: (v) => v.hdpLw,
    wLh: (v) => v.wdpLh,
    ssp: (v) => v.ssp,
    sem: (v) => v.sem,
    rotate: (v, r) => v.sdpRotate(r),
    mode: (v, o, m) => v.sdpMode(o, m),
    qualifier: (v, o, q, n) => v.sdpQualifier(o, q, n),
    screen: (v, o, m, q, n) => v.sdpScreen(o, m, q, n),
  ),
  DemoCalcStrategy.percent: DemoCalls(
    sw: (v) => v.psdp,
    swA: (v) => v.psdpa,
    swI: (v) => v.psdpi,
    h: (v) => v.phdp,
    w: (v) => v.pwdp,
    swPh: (v) => v.psdpPh,
    swLw: (v) => v.psdpLw,
    hLw: (v) => v.phdpLw,
    wLh: (v) => v.pwdpLh,
    ssp: (v) => v.pssp,
    sem: (v) => v.psem,
    rotate: (v, r) => v.psdpRotate(r),
    mode: (v, o, m) => v.psdpMode(o, m),
    qualifier: (v, o, q, n) => v.psdpQualifier(o, q, n),
    screen: (v, o, m, q, n) => v.psdpScreen(o, m, q, n),
  ),
  DemoCalcStrategy.power: DemoCalls(
    sw: (v) => v.pwsdp,
    swA: (v) => v.pwsdpa,
    swI: (v) => v.pwsdpi,
    h: (v) => v.pwhdp,
    w: (v) => v.pwwdp,
    swPh: (v) => v.pwsdpPh,
    swLw: (v) => v.pwsdpLw,
    hLw: (v) => v.pwhdpLw,
    wLh: (v) => v.pwwdpLh,
    ssp: (v) => v.pwssp,
    sem: (v) => v.pwsem,
    rotate: (v, r) => v.pwsdpRotate(r),
    mode: (v, o, m) => v.pwsdpMode(o, m),
    qualifier: (v, o, q, n) => v.pwsdpQualifier(o, q, n),
    screen: (v, o, m, q, n) => v.pwsdpScreen(o, m, q, n),
  ),
  DemoCalcStrategy.fluid: DemoCalls(
    sw: (v) => v.fsdp,
    swA: (v) => v.fsdpa,
    swI: (v) => v.fsdpi,
    h: (v) => v.fhdp,
    w: (v) => v.fwdp,
    swPh: (v) => v.fsdpPh,
    swLw: (v) => v.fsdpLw,
    hLw: (v) => v.fhdpLw,
    wLh: (v) => v.fwdpLh,
    ssp: (v) => v.fssp,
    sem: (v) => v.fsem,
    rotate: (v, r) => v.fsdpRotate(r),
    mode: (v, o, m) => v.fsdpMode(o, m),
    qualifier: (v, o, q, n) => v.fsdpQualifier(o, q, n),
    screen: (v, o, m, q, n) => v.fsdpScreen(o, m, q, n),
  ),
  DemoCalcStrategy.auto: DemoCalls(
    sw: (v) => v.asdp,
    swA: (v) => v.asdpa,
    swI: (v) => v.asdpi,
    h: (v) => v.ahdp,
    w: (v) => v.awdp,
    swPh: (v) => v.asdpPh,
    swLw: (v) => v.asdpLw,
    hLw: (v) => v.ahdpLw,
    wLh: (v) => v.awdpLh,
    ssp: (v) => v.assp,
    sem: (v) => v.asem,
    rotate: (v, r) => v.asdpRotate(r),
    mode: (v, o, m) => v.asdpMode(o, m),
    qualifier: (v, o, q, n) => v.asdpQualifier(o, q, n),
    screen: (v, o, m, q, n) => v.asdpScreen(o, m, q, n),
  ),
  DemoCalcStrategy.logarithmic: DemoCalls(
    sw: (v) => v.logsdp,
    swA: (v) => v.logsdpa,
    swI: (v) => v.logsdpi,
    h: (v) => v.loghdp,
    w: (v) => v.logwdp,
    swPh: (v) => v.logsdpPh,
    swLw: (v) => v.logsdpLw,
    hLw: (v) => v.loghdpLw,
    wLh: (v) => v.logwdpLh,
    ssp: (v) => v.logssp,
    sem: (v) => v.logsem,
    rotate: (v, r) => v.logsdpRotate(r),
    mode: (v, o, m) => v.logsdpMode(o, m),
    qualifier: (v, o, q, n) => v.logsdpQualifier(o, q, n),
    screen: (v, o, m, q, n) => v.logsdpScreen(o, m, q, n),
  ),
  DemoCalcStrategy.interpolated: DemoCalls(
    sw: (v) => v.isdp,
    swA: (v) => v.isdpa,
    swI: (v) => v.isdpi,
    h: (v) => v.ihdp,
    w: (v) => v.iwdp,
    swPh: (v) => v.isdpPh,
    swLw: (v) => v.isdpLw,
    hLw: (v) => v.ihdpLw,
    wLh: (v) => v.iwdpLh,
    ssp: (v) => v.issp,
    sem: (v) => v.isem,
    rotate: (v, r) => v.isdpRotate(r),
    mode: (v, o, m) => v.isdpMode(o, m),
    qualifier: (v, o, q, n) => v.isdpQualifier(o, q, n),
    screen: (v, o, m, q, n) => v.isdpScreen(o, m, q, n),
  ),
  DemoCalcStrategy.diagonal: DemoCalls(
    sw: (v) => v.dgsdp,
    swA: (v) => v.dgsdpa,
    swI: (v) => v.dgsdpi,
    h: (v) => v.dghdp,
    w: (v) => v.dgwdp,
    swPh: (v) => v.dgsdpPh,
    swLw: (v) => v.dgsdpLw,
    hLw: (v) => v.dghdpLw,
    wLh: (v) => v.dgwdpLh,
    ssp: (v) => v.dgssp,
    sem: (v) => v.dgsem,
    rotate: (v, r) => v.dgsdpRotate(r),
    mode: (v, o, m) => v.dgsdpMode(o, m),
    qualifier: (v, o, q, n) => v.dgsdpQualifier(o, q, n),
    screen: (v, o, m, q, n) => v.dgsdpScreen(o, m, q, n),
  ),
  DemoCalcStrategy.perimeter: DemoCalls(
    sw: (v) => v.prsdp,
    swA: (v) => v.prsdpa,
    swI: (v) => v.prsdpi,
    h: (v) => v.prhdp,
    w: (v) => v.prwdp,
    swPh: (v) => v.prsdpPh,
    swLw: (v) => v.prsdpLw,
    hLw: (v) => v.prhdpLw,
    wLh: (v) => v.prwdpLh,
    ssp: (v) => v.prssp,
    sem: (v) => v.prsem,
    rotate: (v, r) => v.prsdpRotate(r),
    mode: (v, o, m) => v.prsdpMode(o, m),
    qualifier: (v, o, q, n) => v.prsdpQualifier(o, q, n),
    screen: (v, o, m, q, n) => v.prsdpScreen(o, m, q, n),
  ),
  DemoCalcStrategy.fit: DemoCalls(
    sw: (v) => v.ftsdp,
    swA: (v) => v.ftsdpa,
    swI: (v) => v.ftsdpi,
    h: (v) => v.fthdp,
    w: (v) => v.ftwdp,
    swPh: (v) => v.ftsdpPh,
    swLw: (v) => v.ftsdpLw,
    hLw: (v) => v.fthdpLw,
    wLh: (v) => v.ftwdpLh,
    ssp: (v) => v.ftssp,
    sem: (v) => v.ftsem,
    rotate: (v, r) => v.ftsdpRotate(r),
    mode: (v, o, m) => v.ftsdpMode(o, m),
    qualifier: (v, o, q, n) => v.ftsdpQualifier(o, q, n),
    screen: (v, o, m, q, n) => v.ftsdpScreen(o, m, q, n),
  ),
  DemoCalcStrategy.fill: DemoCalls(
    sw: (v) => v.flsdp,
    swA: (v) => v.flsdpa,
    swI: (v) => v.flsdpi,
    h: (v) => v.flhdp,
    w: (v) => v.flwdp,
    swPh: (v) => v.flsdpPh,
    swLw: (v) => v.flsdpLw,
    hLw: (v) => v.flhdpLw,
    wLh: (v) => v.flwdpLh,
    ssp: (v) => v.flssp,
    sem: (v) => v.flsem,
    rotate: (v, r) => v.flsdpRotate(r),
    mode: (v, o, m) => v.flsdpMode(o, m),
    qualifier: (v, o, q, n) => v.flsdpQualifier(o, q, n),
    screen: (v, o, m, q, n) => v.flsdpScreen(o, m, q, n),
  ),
  DemoCalcStrategy.density: DemoCalls(
    sw: (v) => v.dsdp,
    swA: (v) => v.dsdpa,
    swI: (v) => v.dsdpi,
    h: (v) => v.dhdp,
    w: (v) => v.dwdp,
    swPh: (v) => v.dsdpPh,
    swLw: (v) => v.dsdpLw,
    hLw: (v) => v.dhdpLw,
    wLh: (v) => v.dwdpLh,
    ssp: (v) => v.dssp,
    sem: (v) => v.dsem,
    rotate: (v, r) => v.dsdpRotate(r),
    mode: (v, o, m) => v.dsdpMode(o, m),
    qualifier: (v, o, q, n) => v.dsdpQualifier(o, q, n),
    screen: (v, o, m, q, n) => v.dsdpScreen(o, m, q, n),
  ),
};

DemoCalcStrategy _current = DemoCalcStrategy.scaled;

/// Publishes the chosen strategy to the `demo*` extensions below it.
class DemoCalcScope extends StatelessWidget {
  final DemoCalcStrategy strategy;
  final WidgetBuilder builder;

  const DemoCalcScope(
      {super.key, required this.strategy, required this.builder});

  @override
  Widget build(BuildContext context) {
    _current = strategy;
    return builder(context);
  }
}

extension DemoCalcNum on num {
  double get demoSwDp => _current.calls.sw(this);
  double get demoSwDpa => _current.calls.swA(this);
  double get demoHdp => _current.calls.h(this);
  double get demoWdp => _current.calls.w(this);
  double get demoSwPh => _current.calls.swPh(this);
  double get demoSwLw => _current.calls.swLw(this);
  double get demoHLw => _current.calls.hLw(this);
  double get demoWLh => _current.calls.wLh(this);
  double demoSdpRotate(num rotated) => _current.calls.rotate(this, rotated);
  double demoSdpMode(num other, UiModeType mode) =>
      _current.calls.mode(this, other, mode);
  double demoSdpQualifier(num other, DpQualifier type, num from) =>
      _current.calls.qualifier(this, other, type, from);
  double demoSdpScreen(
          num other, UiModeType mode, DpQualifier type, num from) =>
      _current.calls.screen(this, other, mode, type, from);
}

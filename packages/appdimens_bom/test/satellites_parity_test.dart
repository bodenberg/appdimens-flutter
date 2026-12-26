import 'package:flutter_test/flutter_test.dart';
import 'package:appdimens_bom/appdimens_bom.dart';

import '../../appdimens_flutter/test/reference_vectors.dart';

const _phoneCfg = ScreenConfiguration(
  screenWidthDp: 392,
  screenHeightDp: 832,
  densityDpi: 440,
  orientation: ScreenConfiguration.orientationPortrait,
);

void main() {
  setUp(() {
    AppDimensScope.clear();
    DimenCache.clear();
    DimenCache.isEnabled = true;
  });

  group('satellite parity', () {
    test('all strategy stems match reference vectors', () {
      AppDimensScope.withMetrics(DimenMetrics.from(_phoneCfg), () {
        void expectVector(String key, double actual) =>
            expect(actual, closeTo(kReferenceVectors[key]!, 1e-6), reason: key);
        expectVector('percent_psdp', 16.psdp);
        expectVector('percent_phdp', 16.phdp);
        expectVector('power_pwsdp', 16.pwsdp);
        expectVector('fluid_fsdp', 16.fsdp);
        expectVector('auto_asdp', 16.asdp);
        expectVector('auto_awdp_800', 800.awdp);
        expectVector('log_logsdp', 16.logsdp);
        expectVector('interp_isdp', 16.isdp);
        expectVector('diag_dgsdp', 16.dgsdp);
        expectVector('perim_prsdp', 16.prsdp);
        expectVector('fill_flsdp', 16.flsdp);
        expectVector('fit_ftsdp', 16.ftsdp);
        expectVector('density_dsdp', 16.dsdp);
        expectVector('power_pwsdpa', 16.pwsdpa);
        expectVector('auto_asdpa', 16.asdpa);
      });
    });

    test('literal percent space family', () {
      AppDimensScope.withMetrics(DimenMetrics.from(_phoneCfg), () {
        expect(50.spaceW, closeTo(kReferenceVectors['spaceW50']!, 1e-9));
        expect(25.spaceH, closeTo(kReferenceVectors['spaceH25']!, 1e-9));
        expect(10.spaceSw, closeTo(kReferenceVectors['spaceSw10']!, 1e-9));
        expect(DimenPercent.spaceSw(-5), closeTo(-0.05 * 392, 1e-9),
            reason:
                'negative percents follow the literal formula (KMP parity)');
        expect(DimenPercent.spaceSw(double.nan), 0.0,
            reason: 'non-finite guard returns zero');
      });
    });

    test('fluid plateaus at both ends', () {
      const small = FakeAppDimensContext(
        configuration: ScreenConfiguration(
          screenWidthDp: 300,
          screenHeightDp: 600,
          densityDpi: 440,
          orientation: ScreenConfiguration.orientationPortrait,
        ),
        density: 2.75,
      );
      AppDimensScope.withMetrics(DimenMetrics.from(small.configuration), () {
        expect(100.fsdp, 80.0, reason: 'below 320 clamps to base×0.8');
      });
    });
  });

  group('percent with aspect ratio follows Scaled', () {
    const landscape = ScreenConfiguration(
      screenWidthDp: 1280,
      screenHeightDp: 800,
      densityDpi: 320,
      fontScale: 1.3,
      orientation: ScreenConfiguration.orientationLandscape,
    );
    for (final (cfg, split) in [
      (_phoneCfg, false),
      (landscape, false),
      (landscape, true),
    ]) {
      test('${cfg.screenWidthDp}x${cfg.screenHeightDp} split=$split', () {
        final m = DimenMetrics.from(cfg, isInMultiWindowMode: split);
        AppDimensScope.withMetrics(m, () {
          final pairs = [
            (16.psdpa, 16.sdpa),
            (16.psdpia, 16.sdpia),
            (16.psdpLha, 16.sdpLha),
            (16.psdpPha, 16.sdpPha),
            (16.phdpa, 16.hdpa),
            (16.phdpLwa, 16.hdpLwa),
            (16.phdpLwi, 16.hdpLwi),
            (16.phdpLwia, 16.hdpLwia),
            (16.phdpPwa, 16.hdpPwa),
            (16.phdpPwi, 16.hdpPwi),
            (16.phdpPwia, 16.hdpPwia),
            (16.pwdpa, 16.wdpa),
            (16.pwdpLha, 16.wdpLha),
            (16.pwdpLhi, 16.wdpLhi),
            (16.pwdpLhia, 16.wdpLhia),
            (16.pwdpPha, 16.wdpPha),
            (16.pwdpPhi, 16.wdpPhi),
            (16.pwdpPhia, 16.wdpPhia),
          ];
          for (final (i, (percent, scaled)) in pairs.indexed) {
            expect(percent, closeTo(scaled, 1e-9), reason: 'pair $i');
          }
          // The chain and the names go through the same kernel.
          expect(DimenPercent.scaled(16).withAspectRatio().resolve(),
              closeTo(16.sdpa, 1e-9));
          if (!split) {
            expect(
                DimenPercent.scaled(16)
                    .withAspectRatio(sensitivityK: 0.01)
                    .resolve(),
                closeTo(16 * m.scaledMultiplier(true, 0.01), 1e-9));
            expect(
                () => DimenPercent.scaled(16)
                    .withAspectRatio(sensitivityK: double.nan)
                    .resolve(),
                throwsArgumentError);
          }
        });
      });
    }

    test('text pixel twins', () {
      AppDimensScope.withMetrics(DimenMetrics.from(landscape), () {
        // follow: base x factor x font scale x density; em: without the scale.
        expect(16.phspPx, closeTo(16.phdp * 1.3 * 2, 1e-9));
        expect(16.pwwspPx, closeTo(16.pwwdp * 1.3 * 2, 1e-9));
        expect(16.psemPx, closeTo(16.psdp * 2, 1e-9));
        expect(16.ahemPx, closeTo(16.ahdp * 2, 1e-9));
        expect(16.logwemPx, closeTo(16.logwdp * 2, 1e-9));
      });
    });
  });

  group('units', () {
    test('sp keeps the physical size and radius follows the circumference', () {
      const scope = FakeAppDimensContext(
          configuration: ScreenConfiguration(densityDpi: 440, fontScale: 1.3));
      final dp = DimenPhysicalUnits.toDpFromMm(10, scope: scope, xdpi: 400);
      expect(dp, closeTo(10 / 25.4 * 400 / 2.75, 1e-9));
      for (final sp in [
        DimenPhysicalUnits.toSpFromMm(10, scope: scope, xdpi: 400),
        DimenPhysicalUnits.toSpFromCm(1, scope: scope, xdpi: 400),
        DimenPhysicalUnits.toSpFromInch(10 / 25.4, scope: scope, xdpi: 400),
      ]) {
        expect(sp * 1.3, closeTo(dp, 1e-9));
      }
      expect(
          DimenPhysicalUnits.radiusFromCircumference(100, UnitType.dp,
              scope: scope),
          closeTo(15.915494309189533, 1e-12));
      expect(
          DimenPhysicalUnits.radiusFromDiameter(10, UnitType.mm,
              scope: scope, xdpi: 400),
          closeTo(dp / 2, 1e-9));
    });

    test('25.4 mm equals 16 dp at the 160 dpi reference', () {
      const base = FakeAppDimensContext();
      expect(
        DimenPhysicalUnits.toDpFromMm(25.4, scope: base),
        kReferenceVectors['units_mm25p4_dp'],
      );
      expect(DimenPhysicalUnits.mmToCm(25.4), 2.54);
      expect(DimenPhysicalUnits.cmToInch(2.54), 1.0);
    });
  });
}

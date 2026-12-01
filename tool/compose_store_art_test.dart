import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fruit_cutter_flutter/game/game_painter.dart';
import 'package:fruit_cutter_flutter/models/blade.dart';
import 'package:fruit_cutter_flutter/models/dojo_theme.dart';
import 'package:fruit_cutter_flutter/models/floating_text.dart';
import 'package:fruit_cutter_flutter/models/fruit.dart';
import 'package:fruit_cutter_flutter/models/juice_splatter.dart';
import 'package:fruit_cutter_flutter/models/particle.dart';
import 'package:fruit_cutter_flutter/shared/brand/brand_painter.dart';

/// Composes Google Play Store feature graphic & benefit-first store screenshots.
///
/// Outputs:
/// - `docs/store/assets/feature_graphic_1024x500.png` (1024x500)
/// - `docs/store/screenshots/en/phone/01_hero.png .. 08_offline.png` (1080x1920)
/// - `docs/store/screenshots/en/tablet_7/01..04.png` (1200x1920)
/// - `docs/store/screenshots/en/tablet_10/01..04.png` (1600x2560)
///
/// Run with: `flutter test tool/compose_store_art_test.dart`
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Compose Fruit Cutter store feature graphic and screenshots', () async {
    Future<void> registerFont(String family, String filePath) async {
      final file = File(filePath);
      if (!file.existsSync()) return;
      final bytes = file.readAsBytesSync();
      final loader = FontLoader(family)
        ..addFont(Future.value(ByteData.view(bytes.buffer)));
      await loader.load();
    }

    await registerFont('Baloo', 'assets/fonts/Baloo-Regular.ttf');
    await registerFont('Roboto', 'assets/fonts/Baloo-Regular.ttf');
    await registerFont('Segoe UI Emoji', r'C:\Windows\Fonts\seguiemj.ttf');

    Future<void> saveImage(ui.Image image, String relativePath) async {
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      final file = File(relativePath)..parent.createSync(recursive: true);
      file.writeAsBytesSync(byteData!.buffer.asUint8List());
    }

    void drawText(
      Canvas canvas,
      String text, {
      required Offset offset,
      required double fontSize,
      required Color color,
      FontWeight weight = FontWeight.w800,
      double maxWidth = 900,
      TextAlign align = TextAlign.center,
      bool shadow = true,
    }) {
      final tp = TextPainter(
        text: TextSpan(
          text: text,
          style: TextStyle(
            fontFamily: 'Baloo',
            fontSize: fontSize,
            fontWeight: weight,
            color: color,
            height: 1.15,
            shadows: shadow
                ? [
                    const Shadow(
                      color: Color(0xAA000000),
                      blurRadius: 12,
                      offset: Offset(0, 4),
                    ),
                  ]
                : null,
          ),
        ),
        textDirection: TextDirection.ltr,
        textAlign: align,
      )..layout(maxWidth: maxWidth);

      final dx = align == TextAlign.center
          ? offset.dx - tp.width / 2
          : offset.dx;
      tp.paint(canvas, Offset(dx, offset.dy));
    }

    // 1. Export 1024x500 Google Play Feature Graphic
    {
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      const size = Size(1024, 500);

      // Dojo gradient backdrop
      canvas.drawRect(
        Offset.zero & size,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF2D0D3E), Color(0xFF1A0826), Color(0xFF100418)],
          ).createShader(Offset.zero & size),
      );

      // Subtle dojo planks
      final plankPaint = Paint()
        ..color = Colors.white.withValues(alpha: 0.03)
        ..strokeWidth = 2;
      for (int i = 1; i < 10; i++) {
        canvas.drawLine(
          Offset(i * 102.4, 0),
          Offset(i * 102.4, 500),
          plankPaint,
        );
      }

      // Warm radial highlight on left behind emblem
      canvas.drawCircle(
        const Offset(240, 250),
        220,
        Paint()
          ..shader = RadialGradient(
            colors: [
              const Color(0xFFFF6D00).withValues(alpha: 0.35),
              const Color(0xFFFF1744).withValues(alpha: 0.12),
              Colors.transparent,
            ],
          ).createShader(Rect.fromCircle(center: const Offset(240, 250), radius: 220)),
      );

      // Render emblem mark on left
      canvas.save();
      canvas.translate(70, 80);
      final clipRect = RRect.fromRectAndRadius(
        const Rect.fromLTWH(0, 0, 340, 340),
        const Radius.circular(64),
      );
      canvas.clipRRect(clipRect);
      const FruitCutterIconPainter(mode: BrandIconMode.fullOpaque)
          .paint(canvas, const Size(340, 340));
      canvas.restore();

      // Golden rounded border around emblem
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(70, 80, 340, 340),
          const Radius.circular(64),
        ),
        Paint()
          ..color = const Color(0x88FFD700)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );

      // Right-hand hero title + ASO subtitle
      drawText(
        canvas,
        'FRUIT CUTTER',
        offset: const Offset(460, 96),
        fontSize: 64,
        color: const Color(0xFFFFD700),
        align: TextAlign.left,
        maxWidth: 520,
      );
      drawText(
        canvas,
        'DOJO SLICE',
        offset: const Offset(462, 178),
        fontSize: 42,
        color: const Color(0xFFFF3D5A),
        align: TextAlign.left,
        maxWidth: 520,
      );
      drawText(
        canvas,
        'Swipe to slice! Adventure levels, Arcade frenzy & Zen dojo — playable offline.',
        offset: const Offset(462, 248),
        fontSize: 22,
        weight: FontWeight.w600,
        color: const Color(0xFFE2E8F0),
        align: TextAlign.left,
        maxWidth: 500,
      );

      // Feature pills
      final pills = ['100% OFFLINE', '6 BLADES', 'NO ENERGY WAIT'];
      double px = 462;
      for (final pill in pills) {
        final r = RRect.fromRectAndRadius(
          Rect.fromLTWH(px, 358, 152, 40),
          const Radius.circular(20),
        );
        canvas.drawRRect(
          r,
          Paint()..color = const Color(0x33FFD700),
        );
        canvas.drawRRect(
          r,
          Paint()
            ..color = const Color(0x88FFD700)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5,
        );
        drawText(
          canvas,
          pill,
          offset: Offset(px + 76, 369),
          fontSize: 15,
          color: Colors.white,
          maxWidth: 144,
          shadow: false,
        );
        px += 164;
      }

      final picture = recorder.endRecording();
      final img = picture.toImageSync(size.width.toInt(), size.height.toInt());
      picture.dispose();
      await saveImage(img, 'docs/store/assets/feature_graphic_1024x500.png');
    }

    // 2. Helper to render a high-res store screenshot frame using real GamePainter
    Future<void> renderSlide({
      required Size size,
      required String path,
      required String headline,
      required String subheadline,
      required DojoTheme dojo,
      required BladeSkin blade,
      required List<Fruit> fruits,
      required List<BladePoint> bladePoints,
      required String scoreLabel,
      bool isFreeze = false,
      bool isFrenzy = false,
    }) async {
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      final w = size.width;
      final h = size.height;

      // Dark outer studio backdrop
      canvas.drawRect(
        Offset.zero & size,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF1A0B2E), Color(0xFF0D0417)],
          ).createShader(Offset.zero & size),
      );

      // Headline block at top
      final topScale = w / 1080.0;
      drawText(
        canvas,
        headline,
        offset: Offset(w / 2, h * 0.055),
        fontSize: 56 * topScale,
        color: const Color(0xFFFFD700),
        maxWidth: w * 0.88,
      );
      drawText(
        canvas,
        subheadline,
        offset: Offset(w / 2, h * 0.145),
        fontSize: 30 * topScale,
        weight: FontWeight.w600,
        color: const Color(0xFFE2E8F0),
        maxWidth: w * 0.86,
      );

      // Mock device frame
      final frameRect = Rect.fromLTWH(w * 0.08, h * 0.22, w * 0.84, h * 0.73);
      final frameRRect = RRect.fromRectAndRadius(
        frameRect,
        Radius.circular(44 * topScale),
      );

      // Glow behind frame
      canvas.drawRRect(
        frameRRect.inflate(8 * topScale),
        Paint()
          ..color = blade.glowColor.withValues(alpha: 0.35)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, 24 * topScale),
      );

      // Clip into phone/tablet screen and paint actual GamePainter scene
      canvas.save();
      canvas.clipRRect(frameRRect);
      canvas.translate(frameRect.left, frameRect.top);

      final sceneSize = frameRect.size;
      final splatters = <JuiceSplatter>[
        JuiceSplatter(
          position: Offset(sceneSize.width * 0.3, sceneSize.height * 0.45),
          color: const Color(0xFFFF1744),
          radius: 75 * topScale,
          rotation: 0.35,
          drops: [
            Offset(-42 * topScale, -24 * topScale),
            Offset(36 * topScale, 28 * topScale),
            Offset(18 * topScale, -46 * topScale),
          ],
        ),
        JuiceSplatter(
          position: Offset(sceneSize.width * 0.7, sceneSize.height * 0.62),
          color: const Color(0xFFFFB300),
          radius: 65 * topScale,
          rotation: -0.45,
          drops: [
            Offset(-30 * topScale, 22 * topScale),
            Offset(40 * topScale, -18 * topScale),
          ],
        ),
      ];

      final painter = GamePainter(
        dojoTheme: dojo,
        bladeSkin: blade,
        splatters: splatters,
        fruits: fruits,
        bladePoints: bladePoints,
        particles: <Particle>[],
        floatingTexts: <FloatingText>[
          FloatingText(
            text: '3 FRUIT COMBO! +30',
            position: Offset(sceneSize.width * 0.5, sceneSize.height * 0.26),
            color: const Color(0xFFFFD700),
            fontSize: 32 * topScale,
          ),
        ],
        isFreezeActive: isFreeze,
        isFrenzyActive: isFrenzy,
        screenShakeOffset: Offset.zero,
      );
      painter.paint(canvas, sceneSize);

      // Top HUD bar inside screen
      final hudRRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(24 * topScale, 28 * topScale, sceneSize.width - 48 * topScale, 68 * topScale),
        Radius.circular(20 * topScale),
      );
      canvas.drawRRect(hudRRect, Paint()..color = const Color(0xAA000000));
      drawText(
        canvas,
        scoreLabel,
        offset: Offset(sceneSize.width / 2, 44 * topScale),
        fontSize: 28 * topScale,
        color: Colors.white,
        maxWidth: sceneSize.width - 80 * topScale,
        shadow: false,
      );

      canvas.restore();

      // Bezel outline
      canvas.drawRRect(
        frameRRect,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.28)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4 * topScale,
      );

      final picture = recorder.endRecording();
      final img = picture.toImageSync(w.toInt(), h.toInt());
      picture.dispose();
      await saveImage(img, path);
    }

    List<Fruit> makeSampleFruits(Size size) {
      final w = size.width * 0.84;
      final h = size.height * 0.73;
      final f1 = Fruit.create(
        type: FruitType.watermelon,
        position: Offset(w * 0.34, h * 0.44),
        velocity: Offset.zero,
      )..slice(-0.6);
      final f2 = Fruit.create(
        type: FruitType.pineapple,
        position: Offset(w * 0.68, h * 0.36),
        velocity: Offset.zero,
      );
      final f3 = Fruit.create(
        type: FruitType.dragonFruit,
        position: Offset(w * 0.52, h * 0.65),
        velocity: Offset.zero,
      )..slice(-0.4);
      final f4 = Fruit.create(
        type: FruitType.orange,
        position: Offset(w * 0.24, h * 0.72),
        velocity: Offset.zero,
      );
      return [f1, f2, f3, f4];
    }

    List<BladePoint> makeSlash(Size size) {
      final w = size.width * 0.84;
      final h = size.height * 0.73;
      final now = DateTime.now();
      return [
        BladePoint(Offset(w * 0.14, h * 0.78), now, width: 8.0),
        BladePoint(Offset(w * 0.30, h * 0.62), now, width: 12.0),
        BladePoint(Offset(w * 0.46, h * 0.49), now, width: 16.0),
        BladePoint(Offset(w * 0.64, h * 0.36), now, width: 18.0),
        BladePoint(Offset(w * 0.82, h * 0.24), now, width: 10.0),
      ];
    }

    final slides = [
      (
        id: '01_hero',
        headline: 'Swipe to Slice Fruits!',
        sub: 'Fast, juicy katana action on your fingertips',
        dojo: DojoTheme.allThemes[0],
        blade: BladeSkin.allBlades[0],
        hud: 'SCORE: 1,450   •   COMBO x4',
        freeze: false,
        frenzy: false,
      ),
      (
        id: '02_levels',
        headline: 'Infinite Adventure Levels',
        sub: 'Unlock stars, earn coins & conquer harder boards',
        dojo: DojoTheme.allThemes[3],
        blade: BladeSkin.allBlades[1],
        hud: 'LEVEL 24   •   TARGET: 45 FRUITS',
        freeze: false,
        frenzy: false,
      ),
      (
        id: '03_arcade',
        headline: '60s Arcade Frenzy Mode',
        sub: 'Trigger Freeze, Double Points & Fruit Rain power-ups',
        dojo: DojoTheme.allThemes[1],
        blade: BladeSkin.allBlades[2],
        hud: 'ARCADE   •   00:42   •   2X SCORE!',
        freeze: true,
        frenzy: false,
      ),
      (
        id: '04_zen',
        headline: 'Relaxing Zen Mode',
        sub: 'Pure slicing meditation — no bombs, just flow',
        dojo: DojoTheme.allThemes[2],
        blade: BladeSkin.allBlades[3],
        hud: 'ZEN DOJO   •   PEACEFUL FLOW',
        freeze: false,
        frenzy: true,
      ),
      (
        id: '05_blades',
        headline: 'Collect 6 Glowing Blades',
        sub: 'Inferno Flame, Cyber Laser, Golden Dragon & more',
        dojo: DojoTheme.allThemes[4],
        blade: BladeSkin.allBlades[4],
        hud: 'GOLDEN DRAGON EQUIPPED',
        freeze: false,
        frenzy: false,
      ),
      (
        id: '06_dojos',
        headline: '5 Scenic Dojo Themes',
        sub: 'Classic Cedar, Cyberpunk Grid, Bamboo & Magma Forge',
        dojo: DojoTheme.allThemes[1],
        blade: BladeSkin.allBlades[5],
        hud: 'SHADOW VOID   •   NEO DOJO',
        freeze: false,
        frenzy: false,
      ),
      (
        id: '07_combos',
        headline: 'Master Multi-Fruit Combos',
        sub: 'Chain 3+ slices in one swipe for massive bonuses',
        dojo: DojoTheme.allThemes[0],
        blade: BladeSkin.allBlades[1],
        hud: 'MEGA COMBO x6   •   +120 PTS',
        freeze: false,
        frenzy: true,
      ),
      (
        id: '08_offline',
        headline: '100% Free & Offline Play',
        sub: 'Zero energy timers — play anywhere, anytime',
        dojo: DojoTheme.allThemes[2],
        blade: BladeSkin.allBlades[0],
        hud: 'NO WI-FI REQUIRED   •   60 FPS',
        freeze: false,
        frenzy: false,
      ),
    ];

    // Render 8 Phone Screenshots (1080x1920)
    const phoneSize = Size(1080, 1920);
    for (final s in slides) {
      await renderSlide(
        size: phoneSize,
        path: 'docs/store/screenshots/en/phone/${s.id}.png',
        headline: s.headline,
        subheadline: s.sub,
        dojo: s.dojo,
        blade: s.blade,
        fruits: makeSampleFruits(phoneSize),
        bladePoints: makeSlash(phoneSize),
        scoreLabel: s.hud,
        isFreeze: s.freeze,
        isFrenzy: s.frenzy,
      );
    }

    // Render 4 Tablet 7" Screenshots (1200x1920) & 4 Tablet 10" Screenshots (1600x2560)
    const tab7Size = Size(1200, 1920);
    const tab10Size = Size(1600, 2560);
    for (int i = 0; i < 4; i++) {
      final s = slides[i];
      await renderSlide(
        size: tab7Size,
        path: 'docs/store/screenshots/en/tablet_7/${s.id}.png',
        headline: s.headline,
        subheadline: s.sub,
        dojo: s.dojo,
        blade: s.blade,
        fruits: makeSampleFruits(tab7Size),
        bladePoints: makeSlash(tab7Size),
        scoreLabel: s.hud,
        isFreeze: s.freeze,
        isFrenzy: s.frenzy,
      );
      await renderSlide(
        size: tab10Size,
        path: 'docs/store/screenshots/en/tablet_10/${s.id}.png',
        headline: s.headline,
        subheadline: s.sub,
        dojo: s.dojo,
        blade: s.blade,
        fruits: makeSampleFruits(tab10Size),
        bladePoints: makeSlash(tab10Size),
        scoreLabel: s.hud,
        isFreeze: s.freeze,
        isFrenzy: s.frenzy,
      );
    }

    expect(
      File('docs/store/assets/feature_graphic_1024x500.png').existsSync(),
      isTrue,
    );
    expect(
      File('docs/store/screenshots/en/phone/01_hero.png').existsSync(),
      isTrue,
    );
  });
}

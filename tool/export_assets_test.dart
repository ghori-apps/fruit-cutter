import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fruit_cutter_flutter/shared/brand/brand_painter.dart';

/// Exports all original Fruit Cutter icons across Android, iOS, Web & Store.
///
/// Run with: `flutter test tool/export_assets_test.dart`
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Export all Fruit Cutter launcher, adaptive, iOS & store icons', () async {
    Future<void> exportPng(
      CustomPainter painter,
      int sizePx,
      String relativePath,
    ) async {
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      painter.paint(canvas, Size.square(sizePx.toDouble()));
      final picture = recorder.endRecording();
      final image = picture.toImageSync(sizePx, sizePx);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      picture.dispose();
      image.dispose();

      final file = File(relativePath)..parent.createSync(recursive: true);
      file.writeAsBytesSync(byteData!.buffer.asUint8List());
    }

    // 1. Canonical Brand Assets
    await exportPng(
      const FruitCutterIconPainter(mode: BrandIconMode.foregroundOnly),
      432,
      'assets/brand/icon/adaptive_foreground.png',
    );
    await exportPng(
      const FruitCutterIconPainter(mode: BrandIconMode.backgroundOnly),
      432,
      'assets/brand/icon/adaptive_background.png',
    );
    await exportPng(
      const FruitCutterIconPainter(mode: BrandIconMode.monochrome),
      432,
      'assets/brand/icon/adaptive_monochrome.png',
    );
    await exportPng(
      const FruitCutterIconPainter(mode: BrandIconMode.fullOpaque),
      512,
      'assets/brand/icon/play_store_512.png',
    );
    await exportPng(
      const FruitCutterIconPainter(mode: BrandIconMode.fullOpaque),
      1024,
      'assets/brand/icon/ios_1024.png',
    );

    // 2. Google Play Store Icon
    await exportPng(
      const FruitCutterIconPainter(mode: BrandIconMode.fullOpaque),
      512,
      'docs/store/assets/icon_512.png',
    );

    // 3. Android Adaptive Layers (drawable-nodpi)
    await exportPng(
      const FruitCutterIconPainter(mode: BrandIconMode.foregroundOnly),
      432,
      'android/app/src/main/res/drawable-nodpi/ic_launcher_foreground.png',
    );
    await exportPng(
      const FruitCutterIconPainter(mode: BrandIconMode.backgroundOnly),
      432,
      'android/app/src/main/res/drawable-nodpi/ic_launcher_background.png',
    );
    await exportPng(
      const FruitCutterIconPainter(mode: BrandIconMode.monochrome),
      432,
      'android/app/src/main/res/drawable-nodpi/ic_launcher_monochrome.png',
    );

    // 4. Android Legacy Mipmaps
    final androidMipmaps = <String, int>{
      'mdpi': 48,
      'hdpi': 72,
      'xhdpi': 96,
      'xxhdpi': 144,
      'xxxhdpi': 192,
    };
    for (final entry in androidMipmaps.entries) {
      await exportPng(
        const FruitCutterIconPainter(mode: BrandIconMode.fullOpaque),
        entry.value,
        'android/app/src/main/res/mipmap-${entry.key}/ic_launcher.png',
      );
    }

    // 5. iOS AppIcon.appiconset
    final iosSizes = <String, int>{
      'Icon-App-20x20@1x.png': 20,
      'Icon-App-20x20@2x.png': 40,
      'Icon-App-20x20@3x.png': 60,
      'Icon-App-29x29@1x.png': 29,
      'Icon-App-29x29@2x.png': 58,
      'Icon-App-29x29@3x.png': 87,
      'Icon-App-40x40@1x.png': 40,
      'Icon-App-40x40@2x.png': 80,
      'Icon-App-40x40@3x.png': 120,
      'Icon-App-60x60@2x.png': 120,
      'Icon-App-60x60@3x.png': 180,
      'Icon-App-76x76@1x.png': 76,
      'Icon-App-76x76@2x.png': 152,
      'Icon-App-83.5x83.5@2x.png': 167,
      'Icon-App-1024x1024@1x.png': 1024,
    };
    for (final entry in iosSizes.entries) {
      await exportPng(
        const FruitCutterIconPainter(mode: BrandIconMode.fullOpaque),
        entry.value,
        'ios/Runner/Assets.xcassets/AppIcon.appiconset/${entry.key}',
      );
    }

    // 6. Web Icons & Favicon
    await exportPng(
      const FruitCutterIconPainter(mode: BrandIconMode.fullOpaque),
      64,
      'web/favicon.png',
    );
    await exportPng(
      const FruitCutterIconPainter(mode: BrandIconMode.fullOpaque),
      192,
      'web/icons/Icon-192.png',
    );
    await exportPng(
      const FruitCutterIconPainter(mode: BrandIconMode.fullOpaque),
      512,
      'web/icons/Icon-512.png',
    );
    await exportPng(
      const FruitCutterIconPainter(mode: BrandIconMode.fullOpaque),
      192,
      'web/icons/Icon-maskable-192.png',
    );
    await exportPng(
      const FruitCutterIconPainter(mode: BrandIconMode.fullOpaque),
      512,
      'web/icons/Icon-maskable-512.png',
    );

    expect(File('docs/store/assets/icon_512.png').existsSync(), isTrue);
    expect(
      File('android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png').existsSync(),
      isTrue,
    );
    expect(
      File('ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-1024x1024@1x.png')
          .existsSync(),
      isTrue,
    );
  });
}

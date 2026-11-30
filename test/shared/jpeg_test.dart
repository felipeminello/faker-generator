import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:fake_generator/image_generator/data/psychedelic_recipe.dart';
import 'package:fake_generator/shared/data/jpeg.dart';

/// The markers of [jpeg] (the byte after each 0xFF that starts a segment),
/// up to the start of the scan, and the scan's end.
List<int> _markers(Uint8List jpeg) {
  final markers = <int>[];
  var at = 0;
  while (at < jpeg.length - 1) {
    expect(jpeg[at], 0xFF, reason: 'segment at $at');
    final marker = jpeg[at + 1];
    markers.add(marker);
    if (marker == 0xD8) {
      at += 2;
      continue;
    }
    if (marker == 0xDA) break;
    at += 2 + (jpeg[at + 2] << 8 | jpeg[at + 3]);
  }
  markers.add(jpeg[jpeg.length - 1]);
  return markers;
}

/// [jpeg] decoded by the engine, as RGBA bytes.
Future<ui.Image> _decode(Uint8List jpeg) async {
  final codec = await ui.instantiateImageCodec(jpeg);
  return (await codec.getNextFrame()).image;
}

/// Peak signal-to-noise ratio of [rgba] against [rgb], in decibels.
double _psnr(Uint8List rgb, Uint8List rgba) {
  var squares = 0;
  for (var i = 0, j = 0; i < rgb.length; i += 3, j += 4) {
    for (var c = 0; c < 3; c++) {
      final difference = rgb[i + c] - rgba[j + c];
      squares += difference * difference;
    }
  }
  if (squares == 0) return double.infinity;
  return 10 * log(255 * 255 / (squares / rgb.length)) / ln10;
}

void main() {
  group('encodeJpeg', () {
    test('writes a baseline JFIF with the size in SOF0', () {
      final jpeg = encodeJpeg(
        width: 33,
        height: 17,
        rgb: Uint8List(33 * 17 * 3),
      );

      expect(_markers(jpeg), [
        0xD8, // SOI
        0xE0, // APP0 (JFIF)
        0xDB, // DQT
        0xC0, // SOF0: baseline
        0xC4, // DHT
        0xDA, // SOS
        0xD9, // EOI
      ]);
      final sof = jpeg.indexOf(0xC0, 2) + 1;
      final header = ByteData.sublistView(jpeg, sof);
      expect(header.getUint16(3), 17, reason: 'height');
      expect(header.getUint16(5), 33, reason: 'width');
      expect(header.getUint8(7), 3, reason: 'components');
    });

    test('a higher quality takes more bytes', () {
      final pixels = PsychedelicRecipe.fromSeed(5).renderRgb(160, 90);

      final small = encodeJpeg(
        width: 160,
        height: 90,
        rgb: pixels,
        quality: 30,
      );
      final large = encodeJpeg(
        width: 160,
        height: 90,
        rgb: pixels,
        quality: 95,
      );

      expect(large.length, greaterThan(small.length * 2));
    });

    testWidgets('decodes back to the same flat color', (tester) async {
      final rgb = Uint8List(24 * 16 * 3);
      for (var i = 0; i < rgb.length; i += 3) {
        rgb.setAll(i, const [200, 120, 40]);
      }
      final jpeg = encodeJpeg(width: 24, height: 16, rgb: rgb, quality: 90);

      final rgba = await tester.runAsync(() async {
        final image = await _decode(jpeg);
        expect([image.width, image.height], [24, 16]);
        final bytes = await image.toByteData();
        return bytes!.buffer.asUint8List();
      });

      for (var i = 0; i < rgba!.length; i += 4) {
        expect(rgba[i], closeTo(200, 2));
        expect(rgba[i + 1], closeTo(120, 2));
        expect(rgba[i + 2], closeTo(40, 2));
      }
    });

    testWidgets('decodes back close to a picture, odd sizes included', (
      tester,
    ) async {
      // Not a multiple of 16 either way: the padding of the last MCUs must
      // not show. Smooth waves of color, so the half-resolution chroma does
      // not get in the way: a broken DCT or Huffman table would land far
      // below 30 dB.
      const width = 203, height = 117;
      final rgb = Uint8List(width * height * 3);
      for (var y = 0, i = 0; y < height; y++) {
        for (var x = 0; x < width; x++) {
          rgb[i++] = (127.5 + 127.5 * sin(x / 13)).round();
          rgb[i++] = (127.5 + 127.5 * cos(y / 9)).round();
          rgb[i++] = (x + y) * 255 ~/ (width + height);
        }
      }
      final jpeg = encodeJpeg(width: width, height: height, rgb: rgb);

      final rgba = await tester.runAsync(() async {
        final bytes = await (await _decode(jpeg)).toByteData();
        return bytes!.buffer.asUint8List();
      });

      expect(_psnr(rgb, rgba!), greaterThan(36));
    });
  });
}

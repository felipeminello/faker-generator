import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:fake_generator/image_generator/data/psychedelic_recipe.dart';
import 'package:fake_generator/video_generator/data/psychedelic_motion.dart';
import 'package:fake_generator/video_generator/data/timecode.dart';
import 'package:fake_generator/video_generator/data/video_format.dart';
import 'package:fake_generator/video_generator/data/video_frame_renderer.dart';
import 'package:fake_generator/video_generator/data/video_spec.dart';

import 'video_test_helpers.dart';

/// Largest difference between two pictures of the same size, per byte.
int _maxDifference(Uint8List a, Uint8List b) {
  var largest = 0;
  for (var i = 0; i < a.length; i++) {
    final difference = (a[i] - b[i]).abs();
    if (difference > largest) largest = difference;
  }
  return largest;
}

void main() {
  group('PsychedelicFrame', () {
    test('the still frame leaves the image generator\'s picture as it was', () {
      final recipe = PsychedelicRecipe.fromSeed(11);

      expect(
        recipe.renderRgb(40, 30, frame: PsychedelicMotion.fromSeed(11).at(0)),
        isNot(recipe.renderRgb(40, 30)),
        reason: 'the first frame of a video is already in motion',
      );
      expect(
        recipe.renderRgb(40, 30, frame: PsychedelicFrame.still),
        recipe.renderRgb(40, 30),
      );
    });
  });

  group('PsychedelicMotion', () {
    final recipe = PsychedelicRecipe.fromSeed(21);
    final motion = PsychedelicMotion.fromSeed(21);

    test('moves the picture from one frame to the next', () {
      expect(
        recipe.renderRgb(32, 18, frame: motion.at(0)),
        isNot(recipe.renderRgb(32, 18, frame: motion.at(1 / 30))),
      );
    });

    test('ends where it starts, so the video loops without a jump', () {
      for (final loops in [1, 3]) {
        final first = recipe.renderRgb(
          32,
          18,
          frame: motion.at(0, loops: loops),
        );
        final last = recipe.renderRgb(
          32,
          18,
          frame: motion.at(1, loops: loops),
        );

        // Only rounding apart.
        expect(_maxDifference(first, last), lessThanOrEqualTo(2));
      }
    });

    test('goes round once per five seconds or so', () {
      expect(PsychedelicMotion.loopsFor(1), 1);
      expect(PsychedelicMotion.loopsFor(5), 1);
      expect(PsychedelicMotion.loopsFor(8), 2);
      expect(PsychedelicMotion.loopsFor(60), 12);
    });
  });

  group('timecode', () {
    test('writes minutes, seconds and the frame in the second', () {
      expect(timecode(0, 30), '00:00.00');
      expect(timecode(29, 30), '00:00.29');
      expect(timecode(95, 30), '00:03.05');
      expect(timecode(1799, 30), '00:59.29');
      expect(timecode(1800, 30), '01:00.00');
    });

    test('is drawn at the bottom left, and nowhere else', () {
      const width = 320, height = 180;
      final rgb = Uint8List(width * height * 3)
        ..fillRange(0, width * height * 3, 128);

      drawTimecode(rgb, width, height, '00:01.02');

      var changedTop = 0, changedBottomLeft = 0, white = 0;
      for (var y = 0; y < height; y++) {
        for (var x = 0; x < width; x++) {
          final value = rgb[(y * width + x) * 3];
          if (value == 128) continue;
          if (value == 255) white++;
          if (y < height / 2 || x > width / 2) {
            changedTop++;
          } else {
            changedBottomLeft++;
          }
        }
      }
      expect(changedTop, 0);
      expect(changedBottomLeft, greaterThan(0));
      expect(white, greaterThan(0), reason: 'the digits');
    });

    test('is left out of pictures too small to hold it', () {
      final rgb = Uint8List(40 * 20 * 3);

      drawTimecode(rgb, 40, 20, '00:01.02');

      expect(rgb.every((byte) => byte == 0), isTrue);
    });
  });

  group('scaleRgb', () {
    test('keeps a flat color flat', () {
      final small = Uint8List.fromList(List.filled(4 * 3 * 3, 77));

      final large = scaleRgb(small, 4, 3, 9, 5);

      expect(large, hasLength(9 * 5 * 3));
      expect(large.every((byte) => byte == 77), isTrue);
    });

    test('blends between neighbors', () {
      // Black on the left, white on the right.
      final small = Uint8List.fromList([0, 0, 0, 255, 255, 255]);

      final large = scaleRgb(small, 2, 1, 4, 1);

      final reds = [for (var i = 0; i < 12; i += 3) large[i]];
      expect(reds.first, 0);
      expect(reds.last, 255);
      expect(reds[1], inExclusiveRange(0, 255));
      expect(reds[1], lessThan(reds[2]));
    });
  });

  group('VideoFrameRenderer', () {
    const spec = VideoSpec(
      width: 96,
      height: 54,
      seconds: 1,
      format: VideoFormat.mov,
      seed: 4,
    );

    test('draws every frame at the full size, as a JPEG', () {
      final renderer = VideoFrameRenderer(spec);

      expect(renderer.rgb(0), hasLength(96 * 54 * 3));
      expect(isJpeg(renderer.jpeg(0)), isTrue);
    });

    test('is the same for the same seed and frame', () {
      expect(VideoFrameRenderer(spec).rgb(7), VideoFrameRenderer(spec).rgb(7));
      expect(
        VideoFrameRenderer(spec).rgb(7),
        isNot(VideoFrameRenderer(spec).rgb(8)),
      );
    });
  });
}

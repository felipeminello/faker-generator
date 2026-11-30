import 'package:flutter_test/flutter_test.dart';
import 'package:fake_generator/video_generator/data/video_aspect.dart';
import 'package:fake_generator/video_generator/data/video_estimate.dart';

void main() {
  group('VideoEstimate', () {
    test('grows with the length and the size of the video', () {
      VideoEstimate of(VideoAspect aspect, int seconds) => VideoEstimate.of(
        pixels: aspect.pixels,
        seconds: seconds,
        pixelsPerSecond: 50e6,
      );

      final short = of(VideoAspect.widescreen, 5);
      final long = of(VideoAspect.widescreen, 10);
      final wider = of(VideoAspect.ultrawide, 5);

      expect(long.bytes, closeTo(short.bytes * 2, short.bytes * 0.01));
      expect(long.time, greaterThan(short.time));
      expect(wider.bytes, greaterThan(short.bytes));
      expect(wider.time, greaterThan(short.time));
    });

    test('a Full HD second takes about 6 MB, in a range around it', () {
      final estimate = VideoEstimate.of(
        pixels: VideoAspect.widescreen.pixels,
        seconds: 1,
        pixelsPerSecond: 50e6,
      );

      expect(estimate.bytes / (1024 * 1024), closeTo(6, 0.5));
      expect(estimate.minBytes, lessThan(estimate.bytes));
      expect(estimate.maxBytes, greaterThan(estimate.bytes));
    });

    test('takes the time the speed allows, plus starting up', () {
      final estimate = VideoEstimate.of(
        pixels: 1000000,
        seconds: 2,
        pixelsPerSecond: 20e6,
      );

      // 60 frames of a million pixels at 20 million a second.
      expect(estimate.time.inMilliseconds, 3000 + 300);
    });
  });

  group('formatEstimatedTime', () {
    test('rounds to seconds, and to minutes past one', () {
      expect(
        formatEstimatedTime(const Duration(milliseconds: 300)),
        'menos de 1 s',
      );
      expect(formatEstimatedTime(const Duration(milliseconds: 2600)), '≈ 3 s');
      expect(formatEstimatedTime(const Duration(seconds: 59)), '≈ 59 s');
      expect(formatEstimatedTime(const Duration(seconds: 65)), '≈ 1 min 05 s');
    });
  });

  group('formatFileSize', () {
    test('writes KB below a MB, and MB with a decimal comma', () {
      expect(formatFileSize(1000), '1 KB');
      expect(formatFileSize(512 * 1024), '512 KB');
      expect(formatFileSize(1024 * 1024), '1,0 MB');
      expect(formatFileSize(25 * 1024 * 1024 + 300 * 1024), '25,3 MB');
      expect(formatFileSize(250 * 1024 * 1024), '250 MB');
    });
  });
}

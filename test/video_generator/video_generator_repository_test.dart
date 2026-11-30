import 'dart:async';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:fake_generator/video_generator/data/video_aspect.dart';
import 'package:fake_generator/video_generator/data/video_format.dart';
import 'package:fake_generator/video_generator/data/video_frame_renderer.dart';
import 'package:fake_generator/video_generator/data/video_generator_repository.dart';
import 'package:fake_generator/video_generator/data/video_spec.dart';

import 'video_test_helpers.dart';

void main() {
  group('VideoGeneratorRepository', () {
    const spec = VideoSpec(
      width: 64,
      height: 36,
      seconds: 1,
      format: VideoFormat.mov,
      seed: 8,
    );

    test('makes up a spec at the size of the aspect, with a random seed', () {
      final repository = VideoGeneratorRepository(random: Random(1));

      final first = repository.newSpec(
        VideoAspect.vertical,
        seconds: 7,
        format: VideoFormat.avi,
      );
      final second = repository.newSpec(
        VideoAspect.vertical,
        seconds: 7,
        format: VideoFormat.avi,
      );

      expect([first.width, first.height], [1080, 1920]);
      expect(first.seconds, 7);
      expect(first.frameCount, 210);
      expect(first.format, VideoFormat.avi);
      expect(first.seed, isNot(second.seed));
    });

    test('renders every frame in parallel, then packs the video', () async {
      final repository = VideoGeneratorRepository(workers: 3);

      final updates = await repository.generate(spec).toList();

      final frames = updates.whereType<VideoFrameRendered>().toList();
      expect(frames, hasLength(30));
      expect(frames.map((update) => update.framesDone), [
        for (var i = 1; i <= 30; i++) i,
      ]);
      expect(frames.every((update) => isJpeg(update.frame)), isTrue);

      final video = (updates.last as VideoGenerated).video;
      expect(video.spec, spec);
      expect(video.frameCount, 30);
      expect(movBoxes(video.bytes).map((box) => box.type), [
        'ftyp',
        'mdat',
        'moov',
      ]);
      // Frames come back from the isolates in any order, but are packed in
      // the order they play.
      final renderer = VideoFrameRenderer(spec);
      for (final i in [0, 13, 29]) {
        expect(video.frame(i), renderer.jpeg(i));
      }
    });

    test('stops when the subscription is cancelled', () async {
      final repository = VideoGeneratorRepository(workers: 2);
      const long = VideoSpec(
        width: 320,
        height: 180,
        seconds: 3,
        format: VideoFormat.avi,
        seed: 8,
      );
      final updates = <VideoGenerationUpdate>[];
      final firstFrame = Completer<void>();

      final subscription = repository.generate(long).listen((update) {
        updates.add(update);
        if (!firstFrame.isCompleted) firstFrame.complete();
      });
      await firstFrame.future;
      await subscription.cancel();
      final seen = updates.length;
      await Future<void>.delayed(const Duration(milliseconds: 300));

      expect(updates, hasLength(seen));
      expect(updates.whereType<VideoGenerated>(), isEmpty);
    });

    test(
      'repacks a video in another format without drawing it again',
      () async {
        final repository = VideoGeneratorRepository(workers: 2);
        final mov =
            (await repository.generate(spec).last as VideoGenerated).video;

        final avi = repository.repack(mov, VideoFormat.avi);

        expect(avi.spec, spec.withFormat(VideoFormat.avi));
        expect(fourcc(avi.bytes, 0), 'RIFF');
        expect(avi.frameCount, mov.frameCount);
        for (var i = 0; i < mov.frameCount; i++) {
          expect(avi.frame(i), mov.frame(i));
        }
        expect(avi.fileName(2), 'video-64x36-2.avi');
      },
    );

    test('expects more speed from more workers', () {
      expect(
        VideoGeneratorRepository(workers: 4).estimatedPixelsPerSecond,
        4 * VideoGeneratorRepository.pixelsPerSecondPerWorker,
      );
    });
  });
}

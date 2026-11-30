import 'dart:async';
import 'dart:io';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'generated_video_model.dart';
import 'video_aspect.dart';
import 'video_container.dart';
import 'video_format.dart';
import 'video_frame_renderer.dart';
import 'video_spec.dart';

/// What a generation reports while it runs: a frame at a time, then the
/// finished video.
sealed class VideoGenerationUpdate {
  const VideoGenerationUpdate({required this.elapsed});

  /// Time since the generation started.
  final Duration elapsed;
}

/// One more frame is ready.
class VideoFrameRendered extends VideoGenerationUpdate {
  const VideoFrameRendered({
    required this.framesDone,
    required this.frameCount,
    required this.frame,
    required super.elapsed,
  });

  final int framesDone;
  final int frameCount;

  /// The JPEG of the frame just finished, to show how the video is going.
  final Uint8List frame;
}

/// Every frame is ready and packed into the file.
class VideoGenerated extends VideoGenerationUpdate {
  const VideoGenerated(this.video, {required super.elapsed});

  final GeneratedVideoModel video;
}

/// Makes up new videos and renders them.
///
/// Frames are independent, so they are drawn in parallel, one isolate per
/// spare processor core, each taking every n-th frame; this isolate only
/// collects them and packs the file.
class VideoGeneratorRepository {
  VideoGeneratorRepository({Random? random, int? workers})
    : _random = random ?? Random.secure(),
      workers = workers ?? max(1, Platform.numberOfProcessors - 1);

  final Random _random;

  /// Isolates rendering at once: every core but one, which is left to the
  /// interface so the page keeps responding.
  final int workers;

  /// Pixels a single isolate turns into JPEG frames per second, measured on
  /// a 10-core Apple laptop in a release build (performance and efficiency
  /// cores together). Only the first estimate depends on it: each
  /// generation then measures the real speed of the device.
  static const pixelsPerSecondPerWorker = 10e6;

  /// Pixels per second a generation is expected to process on this device
  /// before one has been measured.
  double get estimatedPixelsPerSecond => workers * pixelsPerSecondPerWorker;

  /// A new video of [seconds] in the [aspect] proportions, saved as
  /// [format], with a random seed.
  VideoSpec newSpec(
    VideoAspect aspect, {
    required int seconds,
    required VideoFormat format,
  }) => VideoSpec.of(
    aspect,
    seconds: seconds,
    format: format,
    seed: _random.nextInt(1 << 32),
  );

  /// Renders [spec], reporting each frame as it is ready and then the video.
  ///
  /// Cancelling the subscription stops the isolates right away.
  Stream<VideoGenerationUpdate> generate(VideoSpec spec) {
    final total = spec.frameCount;
    final frames = List<Uint8List?>.filled(total, null);
    final stopwatch = Stopwatch();
    final port = ReceivePort();
    final isolates = <Isolate>[];
    var done = 0;
    var stopped = false;
    late final StreamController<VideoGenerationUpdate> controller;

    void stop() {
      if (stopped) return;
      stopped = true;
      for (final isolate in isolates) {
        isolate.kill(priority: Isolate.immediate);
      }
      port.close();
    }

    void fail(Object error, [StackTrace? stackTrace]) {
      if (stopped) return;
      stop();
      controller
        ..addError(error, stackTrace)
        ..close();
    }

    void receive(Object? message) {
      if (stopped) return;
      if (message case (final int index, final TransferableTypedData data)) {
        final frame = data.materialize().asUint8List();
        frames[index] = frame;
        done++;
        controller.add(
          VideoFrameRendered(
            framesDone: done,
            frameCount: total,
            frame: frame,
            elapsed: stopwatch.elapsed,
          ),
        );
        if (done < total) return;

        stop();
        final file = buildMjpegFile(
          spec.format,
          width: spec.width,
          height: spec.height,
          fps: VideoSpec.fps,
          frames: frames.cast<Uint8List>(),
        );
        controller
          ..add(
            VideoGenerated(
              GeneratedVideoModel(spec: spec, file: file),
              elapsed: stopwatch.elapsed,
            ),
          )
          ..close();
      } else if (message case [final error, final stack]) {
        // An uncaught error in a worker, as `onError` reports it.
        fail(
          VideoGenerationException('$error'),
          stack == null ? null : StackTrace.fromString('$stack'),
        );
      }
    }

    Future<void> start() async {
      stopwatch.start();
      port.listen(receive);
      final count = min(workers, total);
      try {
        for (var first = 0; first < count; first++) {
          final isolate = await Isolate.spawn(
            _renderFrames,
            (spec: spec, first: first, step: count, port: port.sendPort),
            onError: port.sendPort,
            debugName: 'video frames $first',
          );
          // Cancelled while it was starting.
          if (stopped) {
            isolate.kill(priority: Isolate.immediate);
            return;
          }
          isolates.add(isolate);
        }
      } on Object catch (error, stackTrace) {
        fail(error, stackTrace);
      }
    }

    controller = StreamController<VideoGenerationUpdate>(
      onListen: start,
      onCancel: stop,
    );
    return controller.stream;
  }

  /// [video] in another file [format]. Only the container changes: the
  /// frames are copied over as they are, which takes a moment even for a
  /// long video.
  GeneratedVideoModel repack(GeneratedVideoModel video, VideoFormat format) =>
      GeneratedVideoModel(
        spec: video.spec.withFormat(format),
        file: buildMjpegFile(
          format,
          width: video.spec.width,
          height: video.spec.height,
          fps: VideoSpec.fps,
          frames: [for (var i = 0; i < video.frameCount; i++) video.frame(i)],
        ),
      );

  /// Worker isolate: renders frames `first`, `first + step`, … and sends
  /// each JPEG back without copying it.
  static void _renderFrames(
    ({VideoSpec spec, int first, int step, SendPort port}) job,
  ) {
    final renderer = VideoFrameRenderer(job.spec);
    for (var i = job.first; i < job.spec.frameCount; i += job.step) {
      job.port.send((i, TransferableTypedData.fromList([renderer.jpeg(i)])));
    }
  }
}

/// A video could not be rendered.
class VideoGenerationException implements Exception {
  const VideoGenerationException(this.message);

  final String message;

  @override
  String toString() => 'VideoGenerationException: $message';
}

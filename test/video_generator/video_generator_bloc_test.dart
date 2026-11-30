import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fake_generator/shared/data/list_export_repository.dart';
import 'package:fake_generator/video_generator/bloc/video_generator_bloc.dart';
import 'package:fake_generator/video_generator/data/generated_video_model.dart';
import 'package:fake_generator/video_generator/data/video_aspect.dart';
import 'package:fake_generator/video_generator/data/video_container.dart';
import 'package:fake_generator/video_generator/data/video_download_repository.dart';
import 'package:fake_generator/video_generator/data/video_format.dart';
import 'package:fake_generator/video_generator/data/video_generator_repository.dart';
import 'package:fake_generator/video_generator/data/video_spec.dart';

import 'video_test_helpers.dart';

/// A repository whose generations the test drives by hand, with a seed the
/// tests know in advance.
class _FakeVideoRepository extends VideoGeneratorRepository {
  _FakeVideoRepository() : super(workers: 4);

  final specs = <VideoSpec>[];
  late StreamController<VideoGenerationUpdate> controller;
  var cancelled = 0;

  @override
  VideoSpec newSpec(
    VideoAspect aspect, {
    required int seconds,
    required VideoFormat format,
  }) => VideoSpec.of(aspect, seconds: seconds, format: format, seed: 1);

  @override
  Stream<VideoGenerationUpdate> generate(VideoSpec spec) {
    specs.add(spec);
    controller = StreamController(onCancel: () => cancelled++);
    return controller.stream;
  }

  /// Reports frame [done] of the generation, [elapsed] into it.
  void frame(int done, int ms) => controller.add(
    VideoFrameRendered(
      framesDone: done,
      frameCount: specs.last.frameCount,
      frame: _frame(done),
      elapsed: Duration(milliseconds: ms),
    ),
  );

  /// Finishes the generation, [ms] after it started.
  GeneratedVideoModel finish(int ms) {
    final video = _video(specs.last);
    controller
      ..add(VideoGenerated(video, elapsed: Duration(milliseconds: ms)))
      ..close();
    return video;
  }
}

/// A tiny stand-in for a JPEG frame.
Uint8List _frame(int index) =>
    Uint8List.fromList([0xFF, 0xD8, index % 256, 0xFF, 0xD9]);

GeneratedVideoModel _video(VideoSpec spec) => GeneratedVideoModel(
  spec: spec,
  file: buildMjpegFile(
    spec.format,
    width: spec.width,
    height: spec.height,
    fps: VideoSpec.fps,
    frames: [for (var i = 0; i < spec.frameCount; i++) _frame(i)],
  ),
);

/// A save dialog the test answers: [saves] holds what was asked to be saved,
/// and each save completes with what [answer] returns.
class _FakeSaveDialog {
  final saves =
      <
        ({
          String fileName,
          Uint8List bytes,
          String mimeType,
          String? initialDirectory,
        })
      >[];
  Future<Uri?> Function() answer = () async => Uri.file('/tmp/video.mov');

  Future<Uri?> call({
    required String fileName,
    required Uint8List bytes,
    required String mimeType,
    String? initialDirectory,
  }) {
    saves.add((
      fileName: fileName,
      bytes: bytes,
      mimeType: mimeType,
      initialDirectory: initialDirectory,
    ));
    return answer();
  }
}

void main() {
  group('VideoGeneratorBloc', () {
    late _FakeVideoRepository repository;
    late _FakeSaveDialog dialog;
    late GeneratedVideoModel video;

    VideoGeneratorBloc build() => VideoGeneratorBloc(
      repository,
      VideoDownloadRepository(saveFile: dialog.call),
    );

    const speed = 4 * VideoGeneratorRepository.pixelsPerSecondPerWorker;
    const spec = VideoSpec(
      width: 1920,
      height: 1080,
      seconds: 1,
      format: VideoFormat.mov,
      seed: 1,
    );

    setUp(() {
      repository = _FakeVideoRepository();
      dialog = _FakeSaveDialog();
      video = _video(spec);
    });

    /// A state with [video], a 1-second Full HD video, on screen.
    VideoGeneratorState withVideo() => VideoGeneratorState(
      seconds: 1,
      pixelsPerSecond: speed,
      generation: VideoGenerationStatus.done,
      video: video,
    );

    test('starts empty: Full HD, 5 seconds, MOV, with an estimate', () {
      final state = build().state;

      expect(state.aspect, VideoAspect.widescreen);
      expect(state.seconds, 5);
      expect(state.format, VideoFormat.mov);
      expect(state.video, isNull);
      expect(state.canDownload, isFalse);
      expect(state.pixelsPerSecond, speed);
      expect(state.estimate.time, greaterThan(Duration.zero));
      expect(state.estimate.bytes, greaterThan(20 * 1024 * 1024));
    });

    blocTest<VideoGeneratorBloc, VideoGeneratorState>(
      'changes the options, clamping the duration to 1..60 seconds',
      build: build,
      act: (bloc) => bloc
        ..add(const VideoAspectSelected(VideoAspect.vertical))
        ..add(const VideoSecondsChanged(0))
        ..add(const VideoSecondsChanged(999))
        ..add(const VideoFormatSelected(VideoFormat.avi)),
      expect: () => const [
        VideoGeneratorState(
          aspect: VideoAspect.vertical,
          pixelsPerSecond: speed,
        ),
        VideoGeneratorState(
          aspect: VideoAspect.vertical,
          seconds: 1,
          pixelsPerSecond: speed,
        ),
        VideoGeneratorState(
          aspect: VideoAspect.vertical,
          seconds: 60,
          pixelsPerSecond: speed,
        ),
        VideoGeneratorState(
          aspect: VideoAspect.vertical,
          seconds: 60,
          format: VideoFormat.avi,
          pixelsPerSecond: speed,
        ),
      ],
    );

    test('the estimate follows the options', () {
      const short = VideoGeneratorState(seconds: 2, pixelsPerSecond: speed);
      const long = VideoGeneratorState(seconds: 20, pixelsPerSecond: speed);
      const wide = VideoGeneratorState(
        seconds: 2,
        aspect: VideoAspect.ultrawide,
        pixelsPerSecond: speed,
      );

      expect(long.estimate.bytes, greaterThan(short.estimate.bytes * 9));
      expect(long.estimate.time, greaterThan(short.estimate.time));
      expect(wide.estimate.bytes, greaterThan(short.estimate.bytes));
    });

    group('generation', () {
      blocTest<VideoGeneratorBloc, VideoGeneratorState>(
        'renders the options on screen and shows how far it has got',
        build: build,
        seed: () => const VideoGeneratorState(
          aspect: VideoAspect.square,
          seconds: 2,
          format: VideoFormat.avi,
          pixelsPerSecond: speed,
        ),
        act: (bloc) async {
          bloc.add(const VideoRequested());
          await Future<void>.delayed(Duration.zero);
          repository
            ..frame(1, 100)
            ..frame(2, 200);
        },
        verify: (bloc) {
          expect(
            repository.specs.single,
            const VideoSpec(
              width: 1080,
              height: 1080,
              seconds: 2,
              format: VideoFormat.avi,
              seed: 1,
            ),
          );
          final progress = bloc.state.progress!;
          expect(bloc.state.generating, isTrue);
          expect([progress.framesDone, progress.frameCount], [2, 60]);
          expect(progress.fraction, closeTo(2 / 60, 1e-9));
          expect(progress.frame, _frame(2));
          // 58 frames left at 100 ms each.
          expect(progress.remaining, const Duration(milliseconds: 5800));
          expect(bloc.state.canDownload, isFalse);
        },
      );

      blocTest<VideoGeneratorBloc, VideoGeneratorState>(
        'shows the progress at most every 40 ms',
        build: build,
        act: (bloc) async {
          bloc.add(const VideoRequested());
          await Future<void>.delayed(Duration.zero);
          repository
            ..frame(1, 100)
            ..frame(2, 110)
            ..frame(3, 130)
            ..frame(4, 145);
        },
        expect: () => [
          isA<VideoGeneratorState>().having(
            (state) => state.progress!.framesDone,
            'frames done',
            0,
          ),
          isA<VideoGeneratorState>().having(
            (state) => state.progress!.framesDone,
            'frames done',
            1,
          ),
          isA<VideoGeneratorState>().having(
            (state) => state.progress!.framesDone,
            'frames done',
            4,
          ),
        ],
      );

      late GeneratedVideoModel finished;
      blocTest<VideoGeneratorBloc, VideoGeneratorState>(
        'shows the finished video and measures the speed for next time',
        build: build,
        seed: () =>
            const VideoGeneratorState(seconds: 1, pixelsPerSecond: speed),
        act: (bloc) async {
          bloc.add(const VideoRequested());
          await Future<void>.delayed(Duration.zero);
          repository.frame(1, 100);
          finished = repository.finish(1300);
        },
        verify: (bloc) {
          final state = bloc.state;
          expect(state.generation, VideoGenerationStatus.done);
          expect(state.progress, isNull);
          expect(state.video, finished);
          expect(state.position, 0);
          expect(state.frame, _frame(0));
          // 30 Full HD frames in the second past the startup.
          expect(state.pixelsPerSecond, closeTo(30 * 1920 * 1080, 1));
          expect(state.suggestedFileName, 'video-1920x1080-1.mov');
          expect(state.canDownload, isTrue);
        },
      );

      blocTest<VideoGeneratorBloc, VideoGeneratorState>(
        'locks the options while it renders',
        build: build,
        act: (bloc) async {
          bloc.add(const VideoRequested());
          await Future<void>.delayed(Duration.zero);
          bloc
            ..add(const VideoAspectSelected(VideoAspect.square))
            ..add(const VideoSecondsChanged(9))
            ..add(const VideoFormatSelected(VideoFormat.avi))
            ..add(const VideoRequested());
        },
        verify: (bloc) {
          expect(bloc.state.aspect, VideoAspect.widescreen);
          expect(bloc.state.seconds, 5);
          expect(bloc.state.format, VideoFormat.mov);
          expect(repository.specs, hasLength(1));
        },
      );

      blocTest<VideoGeneratorBloc, VideoGeneratorState>(
        'cancelling stops the rendering and keeps the previous video',
        build: build,
        seed: withVideo,
        act: (bloc) async {
          bloc.add(const VideoRequested());
          await Future<void>.delayed(Duration.zero);
          repository.frame(1, 100);
          await Future<void>.delayed(Duration.zero);
          bloc.add(const VideoGenerationCancelled());
          await Future<void>.delayed(Duration.zero);
          // Reports already on their way are dropped.
          repository.frame(2, 200);
        },
        verify: (bloc) {
          expect(repository.cancelled, 1);
          expect(bloc.state.generation, VideoGenerationStatus.cancelled);
          expect(bloc.state.progress, isNull);
          expect(bloc.state.video, same(video));
          expect(bloc.state.canDownload, isTrue);
        },
      );

      blocTest<VideoGeneratorBloc, VideoGeneratorState>(
        'an error is a failed generation',
        build: build,
        act: (bloc) async {
          bloc.add(const VideoRequested());
          await Future<void>.delayed(Duration.zero);
          repository.controller.addError(
            const VideoGenerationException('out of memory'),
          );
        },
        verify: (bloc) {
          expect(bloc.state.generation, VideoGenerationStatus.failed);
          expect(bloc.state.progress, isNull);
          expect(bloc.state.video, isNull);
        },
      );

      blocTest<VideoGeneratorBloc, VideoGeneratorState>(
        'closing the bloc stops the rendering',
        build: build,
        act: (bloc) async {
          bloc.add(const VideoRequested());
          await Future<void>.delayed(Duration.zero);
          await bloc.close();
        },
        verify: (_) => expect(repository.cancelled, 1),
      );
    });

    blocTest<VideoGeneratorBloc, VideoGeneratorState>(
      'another format repacks the video on screen',
      build: build,
      seed: withVideo,
      act: (bloc) => bloc.add(const VideoFormatSelected(VideoFormat.avi)),
      verify: (bloc) {
        final video = bloc.state.video!;
        expect(bloc.state.format, VideoFormat.avi);
        expect(video.spec, spec.withFormat(VideoFormat.avi));
        expect(fourcc(video.bytes, 0), 'RIFF');
        expect(video.frame(17), _frame(17));
        expect(bloc.state.suggestedFileName, 'video-1920x1080-1.avi');
      },
    );

    blocTest<VideoGeneratorBloc, VideoGeneratorState>(
      'clearing drops the video, keeping the options',
      build: build,
      seed: withVideo,
      act: (bloc) => bloc.add(const VideoCleared()),
      expect: () => const [
        VideoGeneratorState(seconds: 1, pixelsPerSecond: speed),
      ],
    );

    group('playback', () {
      blocTest<VideoGeneratorBloc, VideoGeneratorState>(
        'plays at 30 frames a second until paused',
        build: build,
        seed: withVideo,
        act: (bloc) async {
          bloc.add(const VideoPlayToggled());
          await Future<void>.delayed(const Duration(milliseconds: 300));
          bloc.add(const VideoPlayToggled());
        },
        verify: (bloc) {
          expect(bloc.state.playing, isFalse);
          // About 9 frames in 300 ms; timers are not exact.
          expect(bloc.state.position, inInclusiveRange(5, 12));
          expect(bloc.state.frame, _frame(bloc.state.position));
        },
      );

      blocTest<VideoGeneratorBloc, VideoGeneratorState>(
        'goes back to the start after the last frame',
        build: build,
        seed: () => withVideo().copyWith(position: 28),
        act: (bloc) async {
          bloc.add(const VideoPlayToggled());
          await Future<void>.delayed(const Duration(milliseconds: 150));
          bloc.add(const VideoPaused());
        },
        verify: (bloc) {
          expect(bloc.state.playing, isFalse);
          expect(bloc.state.position, inInclusiveRange(0, 6));
        },
      );

      blocTest<VideoGeneratorBloc, VideoGeneratorState>(
        'seeks within the video',
        build: build,
        seed: withVideo,
        act: (bloc) => bloc
          ..add(const VideoSeeked(12))
          ..add(const VideoSeeked(500))
          ..add(const VideoSeeked(-3)),
        expect: () => [
          withVideo().copyWith(position: 12),
          withVideo().copyWith(position: 29),
          withVideo().copyWith(position: 0),
        ],
      );

      blocTest<VideoGeneratorBloc, VideoGeneratorState>(
        'there is nothing to play without a video',
        build: build,
        act: (bloc) => bloc
          ..add(const VideoPlayToggled())
          ..add(const VideoSeeked(3)),
        expect: () => const <VideoGeneratorState>[],
      );

      blocTest<VideoGeneratorBloc, VideoGeneratorState>(
        'a new generation stops the video',
        build: build,
        seed: withVideo,
        act: (bloc) async {
          bloc.add(const VideoPlayToggled());
          await Future<void>.delayed(Duration.zero);
          bloc.add(const VideoRequested());
          await Future<void>.delayed(const Duration(milliseconds: 100));
        },
        verify: (bloc) {
          expect(bloc.state.playing, isFalse);
          expect(bloc.state.position, 0);
        },
      );
    });

    group('download', () {
      blocTest<VideoGeneratorBloc, VideoGeneratorState>(
        'saves the file as it is',
        build: build,
        seed: withVideo,
        act: (bloc) => bloc.add(const VideoDownloadRequested()),
        expect: () => [
          withVideo().withDownload(ExportStatus.saving),
          withVideo().withDownload(
            ExportStatus.saved,
            savedTo: Uri.file('/tmp/video.mov'),
          ),
        ],
        verify: (bloc) {
          final save = dialog.saves.single;
          expect(save.fileName, 'video-1920x1080-1.mov');
          expect(save.mimeType, 'video/quicktime');
          expect(save.initialDirectory, isNull);
          expect(save.bytes, same(video.bytes));
        },
      );

      blocTest<VideoGeneratorBloc, VideoGeneratorState>(
        'a closed dialog is a cancelled download, an error a failed one',
        build: build,
        setUp: () {
          final answers = <Future<Uri?> Function()>[
            () async => null,
            () async => throw const FileSystemException(),
          ];
          dialog.answer = () => answers.removeAt(0)();
        },
        seed: withVideo,
        act: (bloc) async {
          bloc.add(const VideoDownloadRequested());
          await bloc.stream.firstWhere(
            (state) => state.download == ExportStatus.cancelled,
          );
          bloc.add(const VideoDownloadRequested());
        },
        skip: 3,
        expect: () => [withVideo().withDownload(ExportStatus.failed)],
      );

      blocTest<VideoGeneratorBloc, VideoGeneratorState>(
        'there is nothing to save without a video, or while one renders',
        build: build,
        act: (bloc) async {
          bloc.add(const VideoDownloadRequested());
          bloc.add(const VideoRequested());
          await Future<void>.delayed(Duration.zero);
          bloc.add(const VideoDownloadRequested());
        },
        verify: (_) => expect(dialog.saves, isEmpty),
      );

      blocTest<VideoGeneratorBloc, VideoGeneratorState>(
        'numbers the saves in series and reopens the last folder, as for '
        'images',
        build: build,
        setUp: () {
          final answers = [
            Uri.file('/home/qa/videos/a.mov'),
            null,
            Uri.file('/home/qa/outra/b.avi'),
          ];
          dialog.answer = () async => answers.removeAt(0);
        },
        seed: withVideo,
        act: (bloc) async {
          Future<void> download() async {
            bloc.add(const VideoDownloadRequested());
            await bloc.stream.firstWhere(
              (state) => state.download != ExportStatus.saving,
            );
          }

          await download();
          await download(); // cancelled: does not count
          bloc.add(const VideoFormatSelected(VideoFormat.avi));
          await download();
        },
        verify: (bloc) {
          expect(dialog.saves.map((save) => save.fileName), [
            'video-1920x1080-1.mov',
            'video-1920x1080-2.mov',
            'video-1920x1080-2.avi',
          ]);
          expect(dialog.saves.last.mimeType, 'video/x-msvideo');
          expect(dialog.saves.map((save) => save.initialDirectory), [
            null,
            Uri.file('/home/qa/videos').toFilePath(),
            Uri.file('/home/qa/videos').toFilePath(),
          ]);
          expect(bloc.state.downloadCount, 2);
          expect(
            bloc.state.lastDirectory,
            Uri.file('/home/qa/outra').toFilePath(),
          );
          expect(bloc.state.suggestedFileName, 'video-1920x1080-3.avi');
        },
      );
    });
  });
}

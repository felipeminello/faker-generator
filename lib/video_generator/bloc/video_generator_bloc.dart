import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../shared/data/list_export_repository.dart';
import '../../shared/data/save_file.dart';
import '../data/generated_video_model.dart';
import '../data/video_aspect.dart';
import '../data/video_download_repository.dart';
import '../data/video_estimate.dart';
import '../data/video_format.dart';
import '../data/video_generator_repository.dart';
import '../data/video_spec.dart';

part 'video_generator_event.dart';
part 'video_generator_state.dart';

/// Mediates between the video generator UI, the [VideoGeneratorRepository]
/// (rendering, in other isolates) and the [VideoDownloadRepository].
///
/// It also plays the video: a [Timer] moves [VideoGeneratorState.position]
/// along at `VideoSpec.fps` while it plays, timed by a [Stopwatch] so a late
/// tick skips frames instead of slowing the video down. The page pauses it
/// when it is left, and [close] stops both the clock and a generation under
/// way.
class VideoGeneratorBloc
    extends Bloc<VideoGeneratorEvent, VideoGeneratorState> {
  VideoGeneratorBloc(this._repository, this._downloads)
    : super(
        VideoGeneratorState(
          pixelsPerSecond: _repository.estimatedPixelsPerSecond,
        ),
      ) {
    on<VideoAspectSelected>(_onAspectSelected);
    on<VideoSecondsChanged>(_onSecondsChanged);
    on<VideoFormatSelected>(_onFormatSelected);
    on<VideoRequested>(_onRequested);
    on<VideoGenerationCancelled>(_onCancelled);
    on<_VideoGenerationUpdated>(_onUpdated);
    on<_VideoGenerationFailed>(_onFailed);
    on<VideoCleared>(_onCleared);
    on<VideoPlayToggled>(_onPlayToggled);
    on<VideoPaused>(_onPaused);
    on<VideoSeeked>(_onSeeked);
    on<_VideoTicked>(_onTicked);
    on<VideoDownloadRequested>(_onDownloadRequested);
  }

  final VideoGeneratorRepository _repository;
  final VideoDownloadRepository _downloads;

  StreamSubscription<VideoGenerationUpdate>? _subscription;

  /// Numbers the generations, so reports of a cancelled one already queued
  /// are told apart and dropped.
  var _generation = 0;

  Timer? _clock;
  final _stopwatch = Stopwatch();

  /// Frame the clock started from.
  var _clockStart = 0;

  /// Below this the page would show the progress for no visible change.
  static const _progressInterval = Duration(milliseconds: 40);

  void _onAspectSelected(
    VideoAspectSelected event,
    Emitter<VideoGeneratorState> emit,
  ) {
    if (state.generating) return;
    emit(state.copyWith(aspect: event.aspect));
  }

  void _onSecondsChanged(
    VideoSecondsChanged event,
    Emitter<VideoGeneratorState> emit,
  ) {
    if (state.generating) return;
    emit(state.copyWith(seconds: VideoDuration.clamp(event.seconds)));
  }

  void _onFormatSelected(
    VideoFormatSelected event,
    Emitter<VideoGeneratorState> emit,
  ) {
    if (state.generating || event.format == state.format) return;
    final video = state.video;
    emit(
      state.copyWith(
        format: event.format,
        video: video == null ? null : _repository.repack(video, event.format),
      ),
    );
  }

  void _onRequested(VideoRequested event, Emitter<VideoGeneratorState> emit) {
    if (state.generating) return;
    _stopClock();
    final spec = _repository.newSpec(
      state.aspect,
      seconds: state.seconds,
      format: state.format,
    );
    final generation = ++_generation;
    emit(
      state.copyWith(
        generation: VideoGenerationStatus.generating,
        progress: VideoProgress(framesDone: 0, frameCount: spec.frameCount),
        playing: false,
      ),
    );
    _subscription = _repository
        .generate(spec)
        .listen(
          (update) => add(_VideoGenerationUpdated(generation, update)),
          onError: (Object _) => add(_VideoGenerationFailed(generation)),
        );
  }

  void _onUpdated(
    _VideoGenerationUpdated event,
    Emitter<VideoGeneratorState> emit,
  ) {
    if (event.generation != _generation || !state.generating) return;
    switch (event.update) {
      case VideoFrameRendered(
        :final framesDone,
        :final frameCount,
        :final frame,
        :final elapsed,
      ):
        final shown = state.progress;
        if (shown != null &&
            shown.framesDone > 0 &&
            elapsed - shown.elapsed < _progressInterval) {
          return;
        }
        emit(
          state.copyWith(
            progress: VideoProgress(
              framesDone: framesDone,
              frameCount: frameCount,
              frame: frame,
              elapsed: elapsed,
            ),
          ),
        );
      case VideoGenerated(:final video, :final elapsed):
        _subscription = null;
        emit(
          state.copyWith(
            generation: VideoGenerationStatus.done,
            progress: null,
            video: video,
            position: 0,
            pixelsPerSecond: _measuredSpeed(video.spec, elapsed),
          ),
        );
    }
  }

  /// The speed [elapsed] shows for [spec], for the next estimates; the one
  /// so far when the video was too short to measure it.
  double _measuredSpeed(VideoSpec spec, Duration elapsed) {
    final seconds = elapsed.inMicroseconds / 1e6 - VideoEstimate.startupSeconds;
    if (seconds < 0.5) return state.pixelsPerSecond;
    return spec.pixels * spec.frameCount / seconds;
  }

  void _onFailed(
    _VideoGenerationFailed event,
    Emitter<VideoGeneratorState> emit,
  ) {
    if (event.generation != _generation || !state.generating) return;
    _subscription = null;
    emit(
      state.copyWith(generation: VideoGenerationStatus.failed, progress: null),
    );
  }

  void _onCancelled(
    VideoGenerationCancelled event,
    Emitter<VideoGeneratorState> emit,
  ) {
    if (!state.generating) return;
    _stopGeneration();
    emit(
      state.copyWith(
        generation: VideoGenerationStatus.cancelled,
        progress: null,
      ),
    );
  }

  void _onCleared(VideoCleared event, Emitter<VideoGeneratorState> emit) {
    _stopGeneration();
    _stopClock();
    emit(
      state.copyWith(
        generation: VideoGenerationStatus.idle,
        progress: null,
        video: null,
        playing: false,
        position: 0,
      ),
    );
  }

  void _onPlayToggled(
    VideoPlayToggled event,
    Emitter<VideoGeneratorState> emit,
  ) {
    if (state.video == null || state.generating) return;
    if (state.playing) {
      _stopClock();
      emit(state.copyWith(playing: false));
    } else {
      _startClock(state.position);
      emit(state.copyWith(playing: true));
    }
  }

  void _onPaused(VideoPaused event, Emitter<VideoGeneratorState> emit) {
    if (!state.playing) return;
    _stopClock();
    emit(state.copyWith(playing: false));
  }

  void _onSeeked(VideoSeeked event, Emitter<VideoGeneratorState> emit) {
    final video = state.video;
    if (video == null) return;
    final position = event.frame.clamp(0, video.frameCount - 1);
    if (state.playing) _startClock(position);
    emit(state.copyWith(position: position));
  }

  void _onTicked(_VideoTicked event, Emitter<VideoGeneratorState> emit) {
    final video = state.video;
    if (video == null || !state.playing) return;
    final frames = _stopwatch.elapsedMicroseconds * VideoSpec.fps ~/ 1000000;
    final position = (_clockStart + frames) % video.frameCount;
    if (position != state.position) emit(state.copyWith(position: position));
  }

  /// Saves the video on screen when the user asks. The name is numbered
  /// after the saves so far, and the dialog opens in the folder of the last
  /// one, as for images.
  Future<void> _onDownloadRequested(
    VideoDownloadRequested event,
    Emitter<VideoGeneratorState> emit,
  ) async {
    final video = state.video;
    if (video == null || !state.canDownload) return;

    emit(state.withDownload(ExportStatus.saving));
    try {
      final savedTo = await _downloads.save(
        video,
        fileName: state.suggestedFileName!,
        directory: state.lastDirectory,
      );
      emit(
        savedTo == null
            ? state.withDownload(ExportStatus.cancelled)
            : state.withDownload(ExportStatus.saved, savedTo: savedTo),
      );
    } on Exception {
      emit(state.withDownload(ExportStatus.failed));
    }
  }

  void _startClock(int from) {
    _clock?.cancel();
    _clockStart = from;
    _stopwatch
      ..reset()
      ..start();
    // Twice per frame, so no frame waits a whole tick late.
    _clock = Timer.periodic(
      const Duration(microseconds: 1000000 ~/ (VideoSpec.fps * 2)),
      (_) => add(const _VideoTicked()),
    );
  }

  void _stopClock() {
    _clock?.cancel();
    _clock = null;
    _stopwatch.stop();
  }

  void _stopGeneration() {
    _generation++;
    _subscription?.cancel();
    _subscription = null;
  }

  @override
  Future<void> close() {
    _stopClock();
    _stopGeneration();
    return super.close();
  }
}

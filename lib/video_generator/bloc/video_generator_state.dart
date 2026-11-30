part of 'video_generator_bloc.dart';

/// Where generating a video stands. The page shows a message when it turns
/// [failed].
enum VideoGenerationStatus { idle, generating, done, cancelled, failed }

/// How far the generation under way has got.
class VideoProgress {
  const VideoProgress({
    required this.framesDone,
    required this.frameCount,
    this.frame,
    this.elapsed = Duration.zero,
  });

  final int framesDone;
  final int frameCount;

  /// The JPEG of the latest frame done, shown while the rest are drawn.
  final Uint8List? frame;

  /// Time since the generation started.
  final Duration elapsed;

  /// 0..1.
  double get fraction => frameCount == 0 ? 0 : framesDone / frameCount;

  /// Time left at the pace so far; `null` before the first frame.
  Duration? get remaining => framesDone == 0
      ? null
      : elapsed * ((frameCount - framesDone) / framesDone);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is VideoProgress &&
          other.framesDone == framesDone &&
          other.frameCount == frameCount &&
          identical(other.frame, frame) &&
          other.elapsed == elapsed);

  @override
  int get hashCode =>
      Object.hash(framesDone, frameCount, identityHashCode(frame), elapsed);

  @override
  String toString() =>
      'VideoProgress($framesDone/$frameCount, ${elapsed.inMilliseconds} ms)';
}

/// State of the video generator: the options for the next video, the
/// generation under way, the video (if one was generated) and where its
/// playback and download stand.
class VideoGeneratorState {
  const VideoGeneratorState({
    this.aspect = VideoAspect.widescreen,
    this.seconds = VideoDuration.defaultSeconds,
    this.format = VideoFormat.mov,
    required this.pixelsPerSecond,
    this.generation = VideoGenerationStatus.idle,
    this.progress,
    this.video,
    this.playing = false,
    this.position = 0,
    this.download = ExportStatus.idle,
    this.savedTo,
    this.downloadCount = 0,
    this.lastDirectory,
  });

  /// Proportions and size of the next video.
  final VideoAspect aspect;

  /// Length of the next video, already within `VideoDuration.min`..`max`.
  final int seconds;

  /// File format, of the next video and of the one on screen.
  final VideoFormat format;

  /// How fast this device renders, for the estimates: an educated guess
  /// until a generation measures it.
  final double pixelsPerSecond;

  final VideoGenerationStatus generation;

  /// How far the generation has got, while [generation] is
  /// [VideoGenerationStatus.generating]; `null` otherwise.
  final VideoProgress? progress;

  /// The last video generated; `null` before "Gerar" and after "Limpar". It
  /// stays while a new one is generated, until that one is done.
  final GeneratedVideoModel? video;

  /// Whether [video] is playing.
  final bool playing;

  /// The frame of [video] on screen, from 0.
  final int position;

  /// Where the last download stands.
  final ExportStatus download;

  /// Where the last download was saved, once it is [ExportStatus.saved].
  final Uri? savedTo;

  /// How many videos were saved while the app is open. The next download is
  /// suggested as number `downloadCount + 1`, so names do not repeat.
  final int downloadCount;

  /// Folder of the last video saved while the app is open, where the next
  /// save dialog opens; `null` before the first save (or on phones).
  final String? lastDirectory;

  bool get generating => generation == VideoGenerationStatus.generating;

  /// How long the next video should take and how big it should be.
  VideoEstimate get estimate => VideoEstimate.of(
    pixels: aspect.pixels,
    seconds: seconds,
    pixelsPerSecond: pixelsPerSecond,
  );

  /// Name the save dialog will suggest for [video].
  String? get suggestedFileName => video?.fileName(downloadCount + 1);

  /// Whether there is a video to download right now.
  bool get canDownload =>
      video != null && !generating && download != ExportStatus.saving;

  /// The JPEG of the frame on screen.
  Uint8List? get frame => video?.frame(position);

  static const _unchanged = Object();

  VideoGeneratorState copyWith({
    VideoAspect? aspect,
    int? seconds,
    VideoFormat? format,
    double? pixelsPerSecond,
    VideoGenerationStatus? generation,
    Object? progress = _unchanged,
    Object? video = _unchanged,
    bool? playing,
    int? position,
  }) => VideoGeneratorState(
    aspect: aspect ?? this.aspect,
    seconds: seconds ?? this.seconds,
    format: format ?? this.format,
    pixelsPerSecond: pixelsPerSecond ?? this.pixelsPerSecond,
    generation: generation ?? this.generation,
    progress: identical(progress, _unchanged)
        ? this.progress
        : progress as VideoProgress?,
    video: identical(video, _unchanged)
        ? this.video
        : video as GeneratedVideoModel?,
    playing: playing ?? this.playing,
    position: position ?? this.position,
    download: download,
    savedTo: savedTo,
    downloadCount: downloadCount,
    lastDirectory: lastDirectory,
  );

  /// This state with the download at [status] (and saved to [savedTo]).
  /// A save counts towards [downloadCount] and moves [lastDirectory] to
  /// where it went (when that is a folder).
  VideoGeneratorState withDownload(ExportStatus status, {Uri? savedTo}) {
    final saved = status == ExportStatus.saved && savedTo != null;
    return VideoGeneratorState(
      aspect: aspect,
      seconds: seconds,
      format: format,
      pixelsPerSecond: pixelsPerSecond,
      generation: generation,
      progress: progress,
      video: video,
      playing: playing,
      position: position,
      download: status,
      savedTo: savedTo,
      downloadCount: saved ? downloadCount + 1 : downloadCount,
      lastDirectory: (saved ? folderOf(savedTo) : null) ?? lastDirectory,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is VideoGeneratorState &&
          other.aspect == aspect &&
          other.seconds == seconds &&
          other.format == format &&
          other.pixelsPerSecond == pixelsPerSecond &&
          other.generation == generation &&
          other.progress == progress &&
          other.video == video &&
          other.playing == playing &&
          other.position == position &&
          other.download == download &&
          other.savedTo == savedTo &&
          other.downloadCount == downloadCount &&
          other.lastDirectory == lastDirectory);

  @override
  int get hashCode => Object.hash(
    aspect,
    seconds,
    format,
    pixelsPerSecond,
    generation,
    progress,
    video,
    playing,
    position,
    download,
    savedTo,
    downloadCount,
    lastDirectory,
  );

  @override
  String toString() =>
      'VideoGeneratorState(${aspect.ratio}, ${seconds}s, ${format.name}, '
      '${generation.name}, progress: $progress, video: $video, '
      'playing: $playing, position: $position, download: ${download.name}, '
      'downloads: $downloadCount, lastDirectory: $lastDirectory)';
}

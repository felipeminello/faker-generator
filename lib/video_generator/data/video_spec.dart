import 'psychedelic_motion.dart';
import 'video_aspect.dart';
import 'video_format.dart';

/// Limits and the default for the length of a video, in seconds.
abstract final class VideoDuration {
  static const min = 1;

  /// A minute of Full HD already takes a few hundred MB, all of it kept in
  /// memory while the app plays it.
  static const max = 60;

  static const defaultSeconds = 5;

  /// [seconds] brought into [min]..[max].
  static int clamp(int seconds) => seconds.clamp(min, max);
}

/// What to generate: the size, the length, the file format and the seed the
/// picture and its movement are drawn from.
///
/// Any size is accepted here (tests use tiny ones); the page only offers the
/// sizes of [VideoAspect].
class VideoSpec {
  const VideoSpec({
    required this.width,
    required this.height,
    required this.seconds,
    required this.format,
    required this.seed,
  });

  VideoSpec.of(
    VideoAspect aspect, {
    required int seconds,
    required VideoFormat format,
    required int seed,
  }) : this(
         width: aspect.width,
         height: aspect.height,
         seconds: seconds,
         format: format,
         seed: seed,
       );

  /// Frames per second of every video.
  static const fps = 30;

  /// JPEG quality of the frames (1..100): at 75 a Full HD frame of these
  /// colorful pictures takes about 200 KB.
  static const jpegQuality = 75;

  final int width;
  final int height;
  final int seconds;
  final VideoFormat format;
  final int seed;

  int get frameCount => seconds * fps;

  /// The same video in another file [format].
  VideoSpec withFormat(VideoFormat format) => VideoSpec(
    width: width,
    height: height,
    seconds: seconds,
    format: format,
    seed: seed,
  );

  int get pixels => width * height;

  /// How many times the movement goes round (see `PsychedelicMotion`).
  int get loops => PsychedelicMotion.loopsFor(seconds);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is VideoSpec &&
          other.width == width &&
          other.height == height &&
          other.seconds == seconds &&
          other.format == format &&
          other.seed == seed);

  @override
  int get hashCode => Object.hash(width, height, seconds, format, seed);

  @override
  String toString() =>
      'VideoSpec(${width}x$height, ${seconds}s, ${format.name}, seed: $seed)';
}

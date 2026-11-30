import 'video_spec.dart';

/// How long generating a video should take and how big the file should be,
/// worked out before it is generated.
///
/// The size depends on the picture the seed draws (fine stripes take more
/// bytes than broad bands), so it comes with the range most videos fall in.
class VideoEstimate {
  const VideoEstimate({
    required this.time,
    required this.bytes,
    required this.minBytes,
    required this.maxBytes,
  });

  /// For a video of [pixels] per frame and [seconds], on a device that
  /// processes [pixelsPerSecond] (see `VideoGeneratorRepository`).
  factory VideoEstimate.of({
    required int pixels,
    required int seconds,
    required double pixelsPerSecond,
  }) {
    final frames = seconds * VideoSpec.fps;
    final work = pixels * frames / pixelsPerSecond;
    int size(double bitsPerPixel) =>
        (pixels * frames * bitsPerPixel / 8).round() + _overhead * frames;
    return VideoEstimate(
      time: Duration(microseconds: ((work + startupSeconds) * 1e6).round()),
      bytes: size(typicalBitsPerPixel),
      minBytes: size(lowBitsPerPixel),
      maxBytes: size(highBitsPerPixel),
    );
  }

  /// Bits a frame takes per pixel at `VideoSpec.jpegQuality`: the median of
  /// 40 random pictures, and the range 80% of them fell in.
  static const typicalBitsPerPixel = 0.8;
  static const lowBitsPerPixel = 0.47;
  static const highBitsPerPixel = 1.2;

  /// JPEG headers and the container's index, per frame.
  static const _overhead = 640;

  /// Starting the isolates and packing the file.
  static const startupSeconds = 0.3;

  final Duration time;

  /// The most likely size, and the range it most likely falls in.
  final int bytes;
  final int minBytes;
  final int maxBytes;
}

/// "≈ 12 s", "≈ 1 min 05 s", or "menos de 1 s".
String formatEstimatedTime(Duration time) {
  final seconds = (time.inMilliseconds / 1000).round();
  if (seconds < 1) return 'menos de 1 s';
  if (seconds < 60) return '≈ $seconds s';
  final rest = (seconds % 60).toString().padLeft(2, '0');
  return '≈ ${seconds ~/ 60} min $rest s';
}

/// "12,3 MB", "850 KB", with a decimal comma; 1 MB is 1024 × 1024 bytes.
String formatFileSize(int bytes) {
  const kb = 1024, mb = 1024 * 1024;
  if (bytes < mb) return '${(bytes / kb).ceil()} KB';
  final value = bytes / mb;
  final text = value < 100
      ? value.toStringAsFixed(1)
      : value.round().toString();
  return '${text.replaceAll('.', ',')} MB';
}

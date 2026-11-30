import 'dart:typed_data';

import 'video_container.dart';
import 'video_spec.dart';

/// A generated video: what was asked for and the finished file.
///
/// Unlike a generated image, a video is too costly to redraw on demand, so
/// the file itself is kept (in memory, while the app is open). The app plays
/// it straight from these bytes, frame by frame, and saves them as they are.
class GeneratedVideoModel {
  GeneratedVideoModel({required this.spec, required MjpegFile file})
    : bytes = file.bytes,
      _offsets = file.offsets,
      _lengths = file.lengths;

  final VideoSpec spec;

  /// The whole file, ready to be saved.
  final Uint8List bytes;

  final Uint32List _offsets;
  final Uint32List _lengths;

  int get frameCount => _offsets.length;

  /// The JPEG of frame [index], a view into [bytes] (nothing is copied).
  Uint8List frame(int index) => Uint8List.sublistView(
    bytes,
    _offsets[index],
    _offsets[index] + _lengths[index],
  );

  /// Name the save dialog suggests for the [number]th download of the
  /// session, as for images: "video-1920x1080-1.mov",
  /// "video-1920x1080-2.mov"…
  String fileName(int number) =>
      'video-${spec.width}x${spec.height}-$number.${spec.format.extension}';

  /// Two videos are the same when they are the same file: a new generation
  /// with the same seed is still a new video.
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GeneratedVideoModel &&
          other.spec == spec &&
          identical(other.bytes, bytes));

  @override
  int get hashCode => Object.hash(spec, identityHashCode(bytes));

  @override
  String toString() => 'GeneratedVideoModel($spec, ${bytes.length} bytes)';
}

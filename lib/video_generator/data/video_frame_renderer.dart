import 'dart:typed_data';

import '../../image_generator/data/psychedelic_recipe.dart';
import '../../shared/data/jpeg.dart';
import 'psychedelic_motion.dart';
import 'timecode.dart';
import 'video_spec.dart';

/// Draws the frames of a video, each as a JPEG.
///
/// Free of Flutter and of shared state, so each isolate that renders a video
/// runs its own.
class VideoFrameRenderer {
  VideoFrameRenderer(this.spec)
    : _recipe = PsychedelicRecipe.fromSeed(spec.seed),
      _motion = PsychedelicMotion.fromSeed(spec.seed);

  final VideoSpec spec;
  final PsychedelicRecipe _recipe;
  final PsychedelicMotion _motion;

  /// Frame [index] as RGB bytes, with its timecode.
  ///
  /// The picture is computed at half the resolution and scaled up: it is
  /// all smooth gradients, so the difference does not show, and computing
  /// it is most of the cost of a frame (four times fewer pixels). The
  /// timecode is drawn after, at full resolution, so it stays sharp.
  Uint8List rgb(int index) {
    final width = spec.width, height = spec.height;
    final smallWidth = (width + 1) ~/ 2, smallHeight = (height + 1) ~/ 2;
    final small = _recipe.renderRgb(
      smallWidth,
      smallHeight,
      frame: _motion.at(index / spec.frameCount, loops: spec.loops),
    );
    final pixels = scaleRgb(small, smallWidth, smallHeight, width, height);
    drawTimecode(pixels, width, height, timecode(index, VideoSpec.fps));
    return pixels;
  }

  /// Frame [index] as a JPEG.
  Uint8List jpeg(int index) => encodeJpeg(
    width: spec.width,
    height: spec.height,
    rgb: rgb(index),
    quality: VideoSpec.jpegQuality,
  );
}

/// [source], a [width]×[height] RGB picture, resized to [toWidth]×[toHeight]
/// by bilinear interpolation (pixel centers aligned, edges repeated).
Uint8List scaleRgb(
  Uint8List source,
  int width,
  int height,
  int toWidth,
  int toHeight,
) {
  // Where each output column samples the source: the two columns around it
  // (as byte offsets) and the weight of the right one, out of 256.
  final left = Int32List(toWidth), right = Int32List(toWidth);
  final rightWeight = Int32List(toWidth);
  for (var x = 0; x < toWidth; x++) {
    final at = ((x + 0.5) * width / toWidth - 0.5).clamp(0.0, width - 1.0);
    final column = at.floor();
    left[x] = column * 3;
    right[x] = (column + 1 < width ? column + 1 : column) * 3;
    rightWeight[x] = ((at - column) * 256).round();
  }

  final pixels = Uint8List(toWidth * toHeight * 3);
  final stride = width * 3;
  var out = 0;
  for (var y = 0; y < toHeight; y++) {
    final at = ((y + 0.5) * height / toHeight - 0.5).clamp(0.0, height - 1.0);
    final row = at.floor();
    final top = row * stride;
    final bottom = (row + 1 < height ? row + 1 : row) * stride;
    final bottomWeight = ((at - row) * 256).round();
    final topWeight = 256 - bottomWeight;
    for (var x = 0; x < toWidth; x++) {
      final l = left[x], r = right[x];
      final wr = rightWeight[x], wl = 256 - wr;
      for (var channel = 0; channel < 3; channel++) {
        final upper =
            source[top + l + channel] * wl + source[top + r + channel] * wr;
        final lower =
            source[bottom + l + channel] * wl +
            source[bottom + r + channel] * wr;
        pixels[out++] =
            (upper * topWeight + lower * bottomWeight + 32768) >> 16;
      }
    }
  }
  return pixels;
}

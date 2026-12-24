import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

/// Shows a video frame given as JPEG bytes, fitted inside its box.
///
/// `Image.memory` would keep every frame of a playing video in the image
/// cache; this decodes each frame on its own, drops it as soon as the next
/// one is up, and keeps the last one on screen meanwhile. Frames that arrive
/// while one is decoding are skipped but the newest, so a slow device drops
/// frames instead of falling behind.
class VideoFrameImage extends StatefulWidget {
  const VideoFrameImage({
    super.key,
    required this.bytes,
    required this.width,
    required this.height,
  });

  final Uint8List bytes;

  /// Size of the video, in pixels.
  final int width;
  final int height;

  /// Frames are decoded at most this long on their longer side: enough for
  /// the page, and much quicker than decoding a 2560-pixel frame whole.
  static const maxDecodedSide = 1280;

  @override
  State<VideoFrameImage> createState() => _VideoFrameImageState();
}

class _VideoFrameImageState extends State<VideoFrameImage> {
  ui.Image? _image;
  bool _decoding = false;
  Uint8List? _next;

  @override
  void initState() {
    super.initState();
    _show(widget.bytes);
  }

  @override
  void didUpdateWidget(VideoFrameImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(widget.bytes, oldWidget.bytes)) _show(widget.bytes);
  }

  @override
  void dispose() {
    _image?.dispose();
    super.dispose();
  }

  void _show(Uint8List bytes) {
    if (_decoding) {
      _next = bytes;
    } else {
      unawaited(_decode(bytes));
    }
  }

  Future<void> _decode(Uint8List bytes) async {
    _decoding = true;
    try {
      final landscape = widget.width >= widget.height;
      final codec = await ui.instantiateImageCodec(
        bytes,
        targetWidth: landscape && widget.width > VideoFrameImage.maxDecodedSide
            ? VideoFrameImage.maxDecodedSide
            : null,
        targetHeight:
            !landscape && widget.height > VideoFrameImage.maxDecodedSide
            ? VideoFrameImage.maxDecodedSide
            : null,
      );
      final frame = await codec.getNextFrame();
      codec.dispose();
      if (mounted) {
        setState(() {
          _image?.dispose();
          _image = frame.image;
        });
      } else {
        frame.image.dispose();
      }
    } on Exception {
      // A frame that does not decode is skipped; the last one stays.
    } finally {
      _decoding = false;
    }

    final next = _next;
    _next = null;
    if (next != null && mounted) unawaited(_decode(next));
  }

  @override
  Widget build(BuildContext context) {
    return RawImage(
      image: _image,
      width: double.infinity,
      height: double.infinity,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.medium,
    );
  }
}

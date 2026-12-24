import 'dart:math';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../bloc/video_generator_bloc.dart';
import '../data/generated_video_model.dart';
import '../data/video_aspect.dart';
import '../data/video_estimate.dart';
import '../data/video_format.dart';
import '../data/video_spec.dart';
import 'video_frame_image.dart';

/// The video (or the generation under way, or the empty state) in a frame
/// with its proportions, its controls below, and what it is under them.
class VideoPlayerView extends StatelessWidget {
  const VideoPlayerView({
    super.key,
    required this.aspect,
    required this.seconds,
    required this.format,
    required this.progress,
    required this.video,
    required this.frame,
    required this.position,
    required this.playing,
    required this.onPlayToggled,
    required this.onSeek,
    this.fill = false,
  });

  /// The options, which describe the frame before there is a video.
  final VideoAspect aspect;
  final int seconds;
  final VideoFormat format;

  final VideoProgress? progress;
  final GeneratedVideoModel? video;
  final Uint8List? frame;
  final int position;
  final bool playing;
  final VoidCallback onPlayToggled;
  final ValueChanged<int> onSeek;

  /// Whether the frame grows to the largest size the given space holds (the
  /// result pane of a wide window), instead of at most 360 pixels tall.
  final bool fill;

  /// Room left under the frame for the controls and the caption.
  static const _belowFrameHeight = 92.0;

  /// Longer side of the frame, at most, when it fills.
  static const _maxFilledSide = 960.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final progress = this.progress;
    // While a video renders the frame takes its shape; otherwise the shape
    // of the video on screen, or of the one the options describe.
    final video = progress == null ? this.video : null;
    final width = video?.spec.width ?? aspect.width;
    final height = video?.spec.height ?? aspect.height;

    final Widget content;
    if (progress != null) {
      final frame = progress.frame;
      content = Stack(
        fit: StackFit.expand,
        children: [
          if (frame != null)
            Semantics(
              image: true,
              label: 'Prévia do vídeo em geração',
              child: VideoFrameImage(
                bytes: frame,
                width: width,
                height: height,
              ),
            ),
          const ColoredBox(color: Colors.black54),
          _GeneratingLoader(progress: progress),
        ],
      );
    } else if (video != null && frame != null) {
      content = Semantics(
        image: true,
        label:
            'Vídeo psicodélico de ${video.spec.width}×${video.spec.height} '
            'pixels, ${video.spec.seconds} s',
        child: GestureDetector(
          onTap: onPlayToggled,
          child: VideoFrameImage(bytes: frame!, width: width, height: height),
        ),
      );
    } else {
      content = FittedBox(
        fit: BoxFit.scaleDown,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.movie_outlined, size: 48, color: muted),
              const SizedBox(height: 12),
              Text(
                'Nenhum vídeo ainda',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge?.copyWith(color: muted),
              ),
            ],
          ),
        ),
      );
    }

    final aspectRatio = width / height;
    final screen = Container(
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      alignment: Alignment.center,
      child: video == null && progress == null
          ? ColoredBox(
              color: theme.colorScheme.surfaceContainerHighest,
              child: Center(child: content),
            )
          : content,
    );

    final Widget below;
    if (progress != null) {
      below = _ProgressBar(progress: progress);
    } else if (video != null) {
      below = _Controls(
        video: video,
        position: position,
        playing: playing,
        onPlayToggled: onPlayToggled,
        onSeek: onSeek,
      );
    } else {
      below = const SizedBox.shrink();
    }

    final caption = Text(
      video != null
          ? '${video.spec.width} × ${video.spec.height} · '
                '${video.spec.seconds} s · ${VideoSpec.fps} fps · '
                '${video.spec.format.label} · '
                '${formatFileSize(video.bytes.length)}'
          : '$width × $height · $seconds s · ${VideoSpec.fps} fps · '
                '${format.label}',
      textAlign: TextAlign.center,
      style: theme.textTheme.bodySmall?.copyWith(color: muted),
    );

    if (fill) {
      return LayoutBuilder(
        builder: (context, constraints) {
          final maxWidth = min(constraints.maxWidth, _maxFilledSide);
          final maxHeight = min(
            constraints.maxHeight - _belowFrameHeight,
            _maxFilledSide,
          );
          final frameWidth = max(0.0, min(maxWidth, maxHeight * aspectRatio));

          return Center(
            child: SizedBox(
              width: max(frameWidth, min(constraints.maxWidth, 360)),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: frameWidth,
                    height: frameWidth / aspectRatio,
                    child: screen,
                  ),
                  const SizedBox(height: 8),
                  below,
                  const SizedBox(height: 8),
                  caption,
                ],
              ),
            ),
          );
        },
      );
    }

    return Column(
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 360),
          child: AspectRatio(aspectRatio: aspectRatio, child: screen),
        ),
        const SizedBox(height: 8),
        below,
        const SizedBox(height: 8),
        caption,
      ],
    );
  }
}

/// Play/pause, the position slider and the time.
class _Controls extends StatelessWidget {
  const _Controls({
    required this.video,
    required this.position,
    required this.playing,
    required this.onPlayToggled,
    required this.onSeek,
  });

  final GeneratedVideoModel video;
  final int position;
  final bool playing;
  final VoidCallback onPlayToggled;
  final ValueChanged<int> onSeek;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final last = video.frameCount - 1;

    return Row(
      children: [
        IconButton.filledTonal(
          onPressed: onPlayToggled,
          tooltip: playing ? 'Pausar' : 'Reproduzir',
          icon: Icon(playing ? Icons.pause : Icons.play_arrow),
        ),
        Expanded(
          child: Slider(
            value: position.clamp(0, last).toDouble(),
            max: max(1, last).toDouble(),
            onChanged: last == 0 ? null : (value) => onSeek(value.round()),
          ),
        ),
        Text(
          '${_clock(position)} / ${_clock(video.frameCount)}',
          style: theme.textTheme.bodySmall?.copyWith(
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }

  /// Frame [frame] as minutes and seconds: "00:03".
  static String _clock(int frame) {
    final seconds = frame ~/ VideoSpec.fps;
    String two(int value) => value.toString().padLeft(2, '0');
    return '${two(seconds ~/ 60)}:${two(seconds % 60)}';
  }
}

/// The loader over the frame while a video renders: a spinner, saying the
/// video is being generated, and how far it has got. It sits on a dark
/// scrim, so it is white whatever the theme.
class _GeneratingLoader extends StatelessWidget {
  const _GeneratingLoader({required this.progress});

  final VideoProgress progress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final percent = (progress.fraction * 100).floor();

    return Semantics(
      liveRegion: true,
      label: 'Gerando o vídeo, $percent%',
      excludeSemantics: true,
      // Scales down in frames too small for it (a 9:16 video on a phone).
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox.square(
                dimension: 48,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 4,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Gerando o vídeo',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '$percent%',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: Colors.white70,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// How far the generation has got and how long it has left.
class _ProgressBar extends StatelessWidget {
  const _ProgressBar({required this.progress});

  final VideoProgress progress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final percent = (progress.fraction * 100).floor();
    final remaining = progress.remaining;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LinearProgressIndicator(value: progress.fraction),
          const SizedBox(height: 8),
          Text(
            'Gerando… $percent% · quadro ${progress.framesDone} de '
            '${progress.frameCount}'
            '${remaining == null ? '' : ' · faltam ${formatEstimatedTime(remaining)}'}',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}

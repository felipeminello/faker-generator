import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../shared/presentation/count_field.dart';
import '../../shared/presentation/feature_header.dart';
import '../../shared/presentation/generator_actions.dart';
import '../../shared/presentation/responsive.dart';
import '../../shared/presentation/two_pane_layout.dart';
import '../bloc/video_generator_bloc.dart';
import '../data/generated_video_model.dart';
import '../data/video_aspect.dart';
import '../data/video_estimate.dart';
import '../data/video_format.dart';
import '../data/video_spec.dart';
import 'video_player_view.dart';

/// Presentation widget for the video generator.
///
/// It holds no business logic: `VideoGeneratorPage` passes the options, the
/// estimate, the generation under way, the video and its playback, and
/// receives the user's intent through callbacks.
class VideoGeneratorView extends StatelessWidget {
  const VideoGeneratorView({
    super.key,
    required this.aspect,
    required this.seconds,
    required this.format,
    required this.estimate,
    required this.progress,
    required this.video,
    required this.frame,
    required this.position,
    required this.playing,
    required this.fileName,
    required this.saving,
    required this.onAspectSelected,
    required this.onSecondsChanged,
    required this.onFormatSelected,
    required this.onGenerate,
    required this.onCancel,
    required this.onClear,
    required this.onPlayToggled,
    required this.onSeek,
    required this.onDownload,
  });

  final VideoAspect aspect;
  final int seconds;
  final VideoFormat format;

  /// How long the next video should take and how big it should be.
  final VideoEstimate estimate;

  /// The generation under way; `null` when there is none.
  final VideoProgress? progress;

  /// The last video generated, and the JPEG of its frame on screen.
  final GeneratedVideoModel? video;
  final Uint8List? frame;
  final int position;
  final bool playing;

  /// Name the next download will suggest; `null` while there is no video.
  final String? fileName;

  /// Whether the video is being saved.
  final bool saving;

  final ValueChanged<VideoAspect> onAspectSelected;
  final ValueChanged<int> onSecondsChanged;
  final ValueChanged<VideoFormat> onFormatSelected;
  final VoidCallback onGenerate;
  final VoidCallback onCancel;
  final VoidCallback onClear;
  final VoidCallback onPlayToggled;
  final ValueChanged<int> onSeek;

  /// Saves the video; `null` while there is nothing to save (or a save is
  /// under way).
  final VoidCallback? onDownload;

  bool get _generating => progress != null;

  @override
  Widget build(BuildContext context) {
    const header = FeatureHeader(
      icon: Icons.movie,
      title: 'Vídeo',
      description:
          'Vídeos animados, no estilo psicodélico, para testar upload, '
          'players e conversões. Cada um é desenhado quadro a quadro a '
          'partir de um número sorteado e traz a minutagem no canto. '
          'Assista aqui mesmo e use "Download" para salvar o arquivo.',
    );
    Widget options({required bool withEstimate}) => _Options(
      aspect: aspect,
      seconds: seconds,
      format: format,
      estimate: withEstimate ? estimate : null,
      enabled: !_generating,
      onAspectSelected: onAspectSelected,
      onSecondsChanged: onSecondsChanged,
      onFormatSelected: onFormatSelected,
    );
    final actions = GeneratorActions(
      value: _generating ? null : fileName,
      onGenerate: _generating ? onCancel : onGenerate,
      onClear: onClear,
      generateLabel: _generating ? 'Cancelar' : 'Gerar',
      regenerateLabel: 'Gerar outro',
      generateIcon: _generating ? Icons.stop : Icons.refresh,
      secondaryAction: GeneratorSecondaryAction(
        label: saving ? 'Salvando…' : 'Download',
        icon: Icons.download,
        onPressed: onDownload,
      ),
    );
    Widget player({bool fill = false}) => VideoPlayerView(
      aspect: aspect,
      seconds: seconds,
      format: format,
      progress: progress,
      video: video,
      frame: frame,
      position: position,
      playing: playing,
      onPlayToggled: onPlayToggled,
      onSeek: onSeek,
      fill: fill,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        if (useTwoPanes(constraints)) {
          // The estimate is pinned above the actions, so it shows next to
          // "Gerar" however far the options run below the fold.
          return TwoPaneLayout(
            controls: [
              header,
              const SizedBox(height: 20),
              options(withEstimate: false),
            ],
            actions: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Estimate(estimate: estimate, seconds: seconds, format: format),
                const SizedBox(height: 16),
                actions,
              ],
            ),
            result: player(fill: true),
          );
        }

        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Padding(
              padding: pagePadding(context),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Only the actions are pinned: the options plus the
                  // player are taller than a phone, so the rest scrolls.
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          header,
                          const SizedBox(height: 20),
                          options(withEstimate: true),
                          const SizedBox(height: 20),
                          player(),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  actions,
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Proportions, duration, format and what to expect of them.
class _Options extends StatelessWidget {
  const _Options({
    required this.aspect,
    required this.seconds,
    required this.format,
    required this.estimate,
    required this.enabled,
    required this.onAspectSelected,
    required this.onSecondsChanged,
    required this.onFormatSelected,
  });

  final VideoAspect aspect;
  final int seconds;
  final VideoFormat format;

  /// Shown at the foot of the options when given.
  final VideoEstimate? estimate;

  /// Whether the options can be changed: not while a video is rendered.
  final bool enabled;

  final ValueChanged<VideoAspect> onAspectSelected;
  final ValueChanged<int> onSecondsChanged;
  final ValueChanged<VideoFormat> onFormatSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isCompact(context) ? 12 : 20,
        vertical: 16,
      ),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Proporção', style: theme.textTheme.labelLarge),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final option in VideoAspect.values)
                Tooltip(
                  message: option.use,
                  child: ChoiceChip(
                    label: Text(option.label),
                    selected: option == aspect,
                    showCheckmark: false,
                    onSelected: enabled
                        ? (_) => onAspectSelected(option)
                        : null,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 20),
          CountField(
            label: 'Duração (segundos)',
            count: seconds,
            min: VideoDuration.min,
            max: VideoDuration.max,
            enabled: enabled,
            onChanged: onSecondsChanged,
          ),
          const SizedBox(height: 16),
          Text('Formato', style: theme.textTheme.labelLarge),
          const SizedBox(height: 8),
          SegmentedButton<VideoFormat>(
            segments: [
              for (final option in VideoFormat.values)
                ButtonSegment(value: option, label: Text(option.label)),
            ],
            selected: {format},
            showSelectedIcon: false,
            onSelectionChanged: enabled
                ? (selection) => onFormatSelected(selection.single)
                : null,
          ),
          if (estimate case final estimate?) ...[
            const SizedBox(height: 16),
            const Divider(height: 1),
            const SizedBox(height: 16),
            _Estimate(estimate: estimate, seconds: seconds, format: format),
          ],
        ],
      ),
    );
  }
}

/// How long the next video should take, how big it should be, and what it
/// is made of.
class _Estimate extends StatelessWidget {
  const _Estimate({
    required this.estimate,
    required this.seconds,
    required this.format,
  });

  final VideoEstimate estimate;
  final int seconds;
  final VideoFormat format;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _EstimateLine(
          icon: Icons.hourglass_bottom,
          label: 'Tempo para gerar',
          value: formatEstimatedTime(estimate.time),
        ),
        const SizedBox(height: 8),
        _EstimateLine(
          icon: Icons.save_outlined,
          label: 'Tamanho do arquivo',
          value: '≈ ${formatFileSize(estimate.bytes)}',
          detail:
              'de ${formatFileSize(estimate.minBytes)} a '
              '${formatFileSize(estimate.maxBytes)}, conforme as cores '
              'sorteadas',
        ),
        const SizedBox(height: 8),
        Text(
          '${seconds * VideoSpec.fps} quadros a ${VideoSpec.fps} fps, em '
          'Motion JPEG. ${switch (format) {
            VideoFormat.mov => 'MOV abre no QuickTime e no VLC',
            VideoFormat.mp4 => 'MP4 abre no QuickTime e no VLC; navegadores '
                'não tocam MP4 em Motion JPEG',
            VideoFormat.avi => 'AVI abre no Windows Media Player e no VLC',
          }}.',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

/// "⏳ Tempo para gerar   ≈ 3 s", with an optional line of detail under the
/// value.
class _EstimateLine extends StatelessWidget {
  const _EstimateLine({
    required this.icon,
    required this.label,
    required this.value,
    this.detail,
  });

  final IconData icon;
  final String label;
  final String value;
  final String? detail;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: muted),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                children: [
                  Text(label, style: theme.textTheme.bodyMedium),
                  Text(
                    value,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              if (detail case final detail?)
                Text(
                  detail,
                  style: theme.textTheme.bodySmall?.copyWith(color: muted),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

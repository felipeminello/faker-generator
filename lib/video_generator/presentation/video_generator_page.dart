import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../shared/data/list_export_repository.dart';
import '../bloc/video_generator_bloc.dart';
import 'video_generator_view.dart';

/// Presentation page for the video generator.
///
/// The video only plays while the page is on screen: leaving it pauses the
/// video (the Bloc itself, and a generation under way, outlive the page).
class VideoGeneratorPage extends StatefulWidget {
  const VideoGeneratorPage({super.key});

  @override
  State<VideoGeneratorPage> createState() => _VideoGeneratorPageState();
}

class _VideoGeneratorPageState extends State<VideoGeneratorPage> {
  late final VideoGeneratorBloc _bloc;

  @override
  void initState() {
    super.initState();
    _bloc = context.read<VideoGeneratorBloc>();
  }

  @override
  void dispose() {
    if (!_bloc.isClosed) _bloc.add(const VideoPaused());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<VideoGeneratorBloc, VideoGeneratorState>(
          listenWhen: (previous, current) =>
              previous.download != current.download,
          listener: _showDownloadResult,
        ),
        BlocListener<VideoGeneratorBloc, VideoGeneratorState>(
          listenWhen: (previous, current) =>
              previous.generation != current.generation &&
              current.generation == VideoGenerationStatus.failed,
          listener: (context, state) => _showMessage(
            context,
            'Não foi possível gerar o vídeo. Tente uma duração menor.',
          ),
        ),
      ],
      child: BlocBuilder<VideoGeneratorBloc, VideoGeneratorState>(
        builder: (context, state) => VideoGeneratorView(
          aspect: state.aspect,
          seconds: state.seconds,
          format: state.format,
          estimate: state.estimate,
          progress: state.progress,
          video: state.video,
          frame: state.frame,
          position: state.position,
          playing: state.playing,
          fileName: state.suggestedFileName,
          saving: state.download == ExportStatus.saving,
          onAspectSelected: (aspect) => _bloc.add(VideoAspectSelected(aspect)),
          onSecondsChanged: (seconds) =>
              _bloc.add(VideoSecondsChanged(seconds)),
          onFormatSelected: (format) => _bloc.add(VideoFormatSelected(format)),
          onGenerate: () => _bloc.add(const VideoRequested()),
          onCancel: () => _bloc.add(const VideoGenerationCancelled()),
          onClear: () => _bloc.add(const VideoCleared()),
          onPlayToggled: () => _bloc.add(const VideoPlayToggled()),
          onSeek: (frame) => _bloc.add(VideoSeeked(frame)),
          onDownload: state.canDownload
              ? () => _bloc.add(const VideoDownloadRequested())
              : null,
        ),
      ),
    );
  }

  /// Confirms where the video went, or that it could not be saved. A
  /// cancelled dialog needs no message.
  void _showDownloadResult(BuildContext context, VideoGeneratorState state) {
    final message = switch (state.download) {
      ExportStatus.saved => _savedMessage(state.savedTo),
      ExportStatus.failed => 'Não foi possível salvar o vídeo',
      _ => null,
    };
    if (message != null) _showMessage(context, message);
  }

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), duration: const Duration(seconds: 4)),
      );
  }

  /// A file path on desktop; on phones the location is a `content:` URI
  /// that means nothing to the user, so it is left out.
  static String _savedMessage(Uri? savedTo) => savedTo?.scheme == 'file'
      ? 'Vídeo salvo em ${savedTo!.toFilePath()}'
      : 'Vídeo salvo';
}

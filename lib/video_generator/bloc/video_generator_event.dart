part of 'video_generator_bloc.dart';

/// Events accepted by [VideoGeneratorBloc].
sealed class VideoGeneratorEvent {
  const VideoGeneratorEvent();
}

/// Proportions (and so the size) for the next video. Ignored while one is
/// being generated.
class VideoAspectSelected extends VideoGeneratorEvent {
  const VideoAspectSelected(this.aspect);

  final VideoAspect aspect;
}

/// The duration field was edited. Out-of-range values are clamped; ignored
/// while a video is being generated.
class VideoSecondsChanged extends VideoGeneratorEvent {
  const VideoSecondsChanged(this.seconds);

  final int seconds;
}

/// File format. It applies to the video on screen too, whose frames are
/// repacked without being drawn again. Ignored while a video is being
/// generated.
class VideoFormatSelected extends VideoGeneratorEvent {
  const VideoFormatSelected(this.format);

  final VideoFormat format;
}

/// Starts generating a new video with the options on screen.
class VideoRequested extends VideoGeneratorEvent {
  const VideoRequested();
}

/// Stops the generation under way; the previous video (if any) stays.
class VideoGenerationCancelled extends VideoGeneratorEvent {
  const VideoGenerationCancelled();
}

/// Drops the video, keeping the options.
class VideoCleared extends VideoGeneratorEvent {
  const VideoCleared();
}

/// Plays the video from where it is, or pauses it. It plays on repeat: the
/// movement is made to loop without a jump.
class VideoPlayToggled extends VideoGeneratorEvent {
  const VideoPlayToggled();
}

/// Pauses the video, if it is playing (the page sends it when it is left).
class VideoPaused extends VideoGeneratorEvent {
  const VideoPaused();
}

/// Moves the video to [frame] (counted from 0), playing on from there if it
/// was playing.
class VideoSeeked extends VideoGeneratorEvent {
  const VideoSeeked(this.frame);

  final int frame;
}

/// Saves the video on screen, asking the user where.
class VideoDownloadRequested extends VideoGeneratorEvent {
  const VideoDownloadRequested();
}

/// A generation reported progress (or finished). [generation] tells it from
/// the reports of a generation already cancelled.
class _VideoGenerationUpdated extends VideoGeneratorEvent {
  const _VideoGenerationUpdated(this.generation, this.update);

  final int generation;
  final VideoGenerationUpdate update;
}

class _VideoGenerationFailed extends VideoGeneratorEvent {
  const _VideoGenerationFailed(this.generation);

  final int generation;
}

/// The playback clock ticked.
class _VideoTicked extends VideoGeneratorEvent {
  const _VideoTicked();
}

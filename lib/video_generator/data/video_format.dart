/// The file formats a video can be saved in.
///
/// All of them hold the same Motion JPEG frames, which this app encodes by itself
/// (H.264 would need a native encoder on every platform); only the
/// container changes, so each file opens in the system's own player.
enum VideoFormat {
  /// QuickTime: QuickTime Player, VLC and the Apple platforms.
  mov('MOV', 'mov', 'video/quicktime'),

  /// MP4 (ISO base media): QuickTime Player, VLC, ffmpeg and editors.
  /// Browsers and some phone players only take H.264 in it, not JPEG.
  mp4('MP4', 'mp4', 'video/mp4'),

  /// AVI: Windows' own players, VLC and most editors.
  avi('AVI', 'avi', 'video/x-msvideo');

  const VideoFormat(this.label, this.extension, this.mimeType);

  final String label;
  final String extension;
  final String mimeType;
}

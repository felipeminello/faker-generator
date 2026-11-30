/// The proportions a video can be generated in, each at the size the
/// platforms that use it expect.
enum VideoAspect {
  widescreen('16:9', 1920, 1080, 'YouTube, TV'),
  vertical('9:16', 1080, 1920, 'Stories, Reels'),
  portrait('4:5', 1080, 1350, 'Feed'),
  square('1:1', 1080, 1080, 'Quadrado'),
  classic('4:3', 1440, 1080, 'Clássico'),
  ultrawide('21:9', 2560, 1080, 'Ultrawide');

  const VideoAspect(this.ratio, this.width, this.height, this.use);

  /// "16:9".
  final String ratio;

  /// Size of the video, in pixels.
  final int width;
  final int height;

  /// Where this shape is common, in a word or two.
  final String use;

  /// "16:9 (1920×1080)".
  String get label => '$ratio ($width×$height)';

  int get pixels => width * height;
}

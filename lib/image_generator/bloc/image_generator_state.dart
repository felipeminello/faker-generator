part of 'image_generator_bloc.dart';

/// State of the image generator: the chosen size, the picture (if one was
/// generated), where its download stands and, for saving in series, how many
/// images were saved and in which folder the last one went.
class ImageGeneratorState {
  const ImageGeneratorState({
    this.width = ImageSize.defaultWidth,
    this.height = ImageSize.defaultHeight,
    this.image,
    this.preview,
    this.download = ExportStatus.idle,
    this.savedTo,
    this.downloadCount = 0,
    this.lastDirectory,
  });

  /// Size in pixels, already within `ImageSize.min`..`ImageSize.max`.
  final int width;
  final int height;

  /// The generated picture, at [width]×[height]; `null` before "Gerar" and
  /// after "Limpar".
  final GeneratedImageModel? image;

  /// [image] rendered as a small PNG for the page. It is derived from
  /// [image], so it is left out of `==`.
  final Uint8List? preview;

  /// Where the last download stands. It survives resizing, so a second
  /// download cannot start while the save dialog is still open.
  final ExportStatus download;

  /// Where the last download was saved, once it is [ExportStatus.saved].
  final Uri? savedTo;

  /// How many images were saved while the app is open. The next download is
  /// suggested as number `downloadCount + 1`, so names do not repeat.
  final int downloadCount;

  /// Folder of the last image saved while the app is open, where the next
  /// save dialog opens; `null` before the first save (or on phones).
  final String? lastDirectory;

  /// Name the save dialog will suggest for [image].
  String? get suggestedFileName => image?.fileName(downloadCount + 1);

  /// Whether there is a picture to clear or save.
  bool get hasImage => image != null;

  /// Whether there is a picture to download right now.
  bool get canDownload => image != null && download != ExportStatus.saving;

  /// This state with the download at [status] (and saved to [savedTo]).
  /// A save counts towards [downloadCount] and moves [lastDirectory] to
  /// where it went (when that is a folder).
  ImageGeneratorState withDownload(ExportStatus status, {Uri? savedTo}) {
    final saved = status == ExportStatus.saved && savedTo != null;
    return ImageGeneratorState(
      width: width,
      height: height,
      image: image,
      preview: preview,
      download: status,
      savedTo: savedTo,
      downloadCount: saved ? downloadCount + 1 : downloadCount,
      lastDirectory:
          (saved ? ImageDownloadRepository.directoryOf(savedTo) : null) ??
          lastDirectory,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ImageGeneratorState &&
          other.width == width &&
          other.height == height &&
          other.image == image &&
          other.download == download &&
          other.savedTo == savedTo &&
          other.downloadCount == downloadCount &&
          other.lastDirectory == lastDirectory);

  @override
  int get hashCode => Object.hash(
    width,
    height,
    image,
    download,
    savedTo,
    downloadCount,
    lastDirectory,
  );

  @override
  String toString() =>
      'ImageGeneratorState(${width}x$height, image: $image, '
      'download: ${download.name}, downloads: $downloadCount, '
      'lastDirectory: $lastDirectory)';
}

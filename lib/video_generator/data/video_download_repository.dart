import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';

import '../../shared/data/save_file.dart';
import 'generated_video_model.dart';

/// Saves generated videos through the platform's "save as" dialog (a file
/// dialog on desktop, the system document picker on phones).
class VideoDownloadRepository {
  VideoDownloadRepository({SaveFile? saveFile})
    : _saveFile = saveFile ?? _filePickerSave;

  final SaveFile _saveFile;

  /// Saves [video] as it is, suggesting [fileName] and opening the dialog
  /// in [directory] (when given). Returns where it was saved, or `null` when
  /// the user cancelled.
  Future<Uri?> save(
    GeneratedVideoModel video, {
    required String fileName,
    String? directory,
  }) => _saveFile(
    fileName: fileName,
    bytes: video.bytes,
    mimeType: video.spec.format.mimeType,
    initialDirectory: directory,
  );

  static Future<Uri?> _filePickerSave({
    required String fileName,
    required Uint8List bytes,
    required String mimeType,
    String? initialDirectory,
  }) => FilePicker.saveFile(
    dialogTitle: 'Salvar vídeo',
    fileName: fileName,
    bytes: bytes,
    mimeType: mimeType,
    initialDirectory: initialDirectory,
    type: FileType.video,
  );
}

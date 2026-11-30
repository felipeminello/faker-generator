import 'dart:io';
import 'dart:typed_data';

/// Asks the user where to save [bytes] and writes them there; resolves to
/// where the file went, or `null` when the user cancelled. The dialog opens
/// in [initialDirectory] when one is given (desktop only; phones ignore it).
///
/// The repositories that save files take one of these, so tests can stand in
/// for the platform's "save as" dialog.
typedef SaveFile =
    Future<Uri?> Function({
      required String fileName,
      required Uint8List bytes,
      required String mimeType,
      String? initialDirectory,
    });

/// The folder a file was saved in, to open the next save dialog there;
/// `null` when [savedTo] is not a path (Android answers with a `content:`
/// URI).
String? folderOf(Uri savedTo) =>
    savedTo.scheme == 'file' ? File.fromUri(savedTo).parent.path : null;

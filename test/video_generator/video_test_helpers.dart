import 'dart:convert';
import 'dart:typed_data';

/// A QuickTime box: its type and where its payload starts and ends.
typedef MovBox = ({String type, int start, int end});

/// The boxes directly inside `bytes[start..end)`.
List<MovBox> movBoxes(Uint8List bytes, [int start = 0, int? end]) {
  end ??= bytes.length;
  final data = ByteData.sublistView(bytes);
  final boxes = <MovBox>[];
  var at = start;
  while (at < end) {
    final size = data.getUint32(at);
    boxes.add((
      type: ascii.decode(bytes.sublist(at + 4, at + 8)),
      start: at + 8,
      end: at + size,
    ));
    at += size;
  }
  return boxes;
}

/// The box at [path] ("moov/trak/mdia"), searching from the top.
MovBox movBox(Uint8List bytes, String path) {
  MovBox? box;
  for (final type in path.split('/')) {
    final children = movBoxes(bytes, box?.start ?? 0, box?.end);
    box = children.firstWhere((child) => child.type == type);
  }
  return box!;
}

/// The four-character code at [offset].
String fourcc(Uint8List bytes, int offset) =>
    ascii.decode(bytes.sublist(offset, offset + 4));

/// Whether [bytes] is a whole JPEG: SOI at the start, EOI at the end.
bool isJpeg(Uint8List bytes) =>
    bytes.length > 4 &&
    bytes[0] == 0xFF &&
    bytes[1] == 0xD8 &&
    bytes[bytes.length - 2] == 0xFF &&
    bytes[bytes.length - 1] == 0xD9;

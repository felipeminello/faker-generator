import 'dart:convert';
import 'dart:typed_data';

import 'video_format.dart';

/// A video file and where each frame's JPEG sits inside it.
typedef MjpegFile = ({Uint8List bytes, Uint32List offsets, Uint32List lengths});

/// Packs [frames] — one JPEG each, [width]×[height], shown at [fps] frames
/// per second — into a [format] file.
///
/// Every frame is a key frame, so the index is just where each JPEG starts
/// and how long it is. The frames are copied into the file once; the
/// returned offsets let the app play it without copying them again.
MjpegFile buildMjpegFile(
  VideoFormat format, {
  required int width,
  required int height,
  required int fps,
  required List<Uint8List> frames,
}) => switch (format) {
  VideoFormat.mov => _mov(width, height, fps, frames),
  VideoFormat.avi => _avi(width, height, fps, frames),
};

/// QuickTime: a small `ftyp`, every frame back to back in `mdat`, then the
/// `moov` that describes them as one chunk of "Photo - JPEG" samples.
MjpegFile _mov(int width, int height, int fps, List<Uint8List> frames) {
  final count = frames.length;
  final lengths = Uint32List.fromList([for (final f in frames) f.length]);
  final dataSize = lengths.fold<int>(0, (sum, length) => sum + length);

  final ftyp = _box('ftyp', [_ascii('qt  '), _u32(0x20050300), _ascii('qt  ')]);
  final mdatStart = ftyp.length;
  final firstFrame = mdatStart + 8;

  const movieTimescale = 1000;
  final movieDuration = count * movieTimescale ~/ fps;
  final matrix = [
    _u32(0x00010000), _u32(0), _u32(0), //
    _u32(0), _u32(0x00010000), _u32(0),
    _u32(0), _u32(0), _u32(0x40000000),
  ];

  final moov = _box('moov', [
    _box('mvhd', [
      _u32(0), // version and flags
      _u32(0), _u32(0), // created, modified
      _u32(movieTimescale),
      _u32(movieDuration),
      _u32(0x00010000), // rate 1.0
      _u16(0x0100), // volume 1.0
      Uint8List(10),
      ...matrix,
      Uint8List(24), // preview, poster, selection and current times
      _u32(2), // next track id
    ]),
    _box('trak', [
      _box('tkhd', [
        _u32(0x0000000F), // enabled, in movie, in preview, in poster
        _u32(0), _u32(0), // created, modified
        _u32(1), // track id
        _u32(0),
        _u32(movieDuration),
        Uint8List(8),
        _u16(0), _u16(0), _u16(0), _u16(0), // layer, group, volume
        ...matrix,
        _u32(width << 16),
        _u32(height << 16),
      ]),
      _box('mdia', [
        _box('mdhd', [
          _u32(0),
          _u32(0), _u32(0), // created, modified
          _u32(fps), // timescale: one unit per frame
          _u32(count),
          _u16(0), _u16(0), // language, quality
        ]),
        _box('hdlr', [
          _u32(0),
          _ascii('mhlr'),
          _ascii('vide'),
          Uint8List(12),
          _pascal('VideoHandler'),
        ]),
        _box('minf', [
          _box('vmhd', [_u32(1), Uint8List(8)]),
          _box('hdlr', [
            _u32(0),
            _ascii('dhlr'),
            _ascii('alis'),
            Uint8List(12),
            _pascal('DataHandler'),
          ]),
          _box('dinf', [
            _box('dref', [
              _u32(0),
              _u32(1),
              _box('alis', [_u32(1)]), // the data is in this file
            ]),
          ]),
          _box('stbl', [
            _box('stsd', [
              _u32(0),
              _u32(1),
              _box('jpeg', [
                Uint8List(6),
                _u16(1), // data reference
                _u16(0), _u16(0), // version, revision
                _u32(0), // vendor
                _u32(0), _u32(0x200), // temporal and spatial quality
                _u16(width), _u16(height),
                _u32(0x00480000), _u32(0x00480000), // 72 dpi
                _u32(0),
                _u16(1), // frames per sample
                _fixedPascal('Photo - JPEG', 32),
                _u16(24), // depth
                _u16(0xFFFF), // no color table
              ]),
            ]),
            _box('stts', [_u32(0), _u32(1), _u32(count), _u32(1)]),
            _box('stsc', [_u32(0), _u32(1), _u32(1), _u32(count), _u32(1)]),
            _box('stsz', [_u32(0), _u32(0), _u32(count), _u32s(lengths)]),
            _box('stco', [_u32(0), _u32(1), _u32(firstFrame)]),
          ]),
        ]),
      ]),
    ]),
  ]);

  final bytes = Uint8List(firstFrame + dataSize + moov.length);
  final view = ByteData.sublistView(bytes);
  bytes.setRange(0, ftyp.length, ftyp);
  view.setUint32(mdatStart, 8 + dataSize);
  bytes.setRange(mdatStart + 4, mdatStart + 8, ascii.encode('mdat'));
  final offsets = Uint32List(count);
  var position = firstFrame;
  for (var i = 0; i < count; i++) {
    offsets[i] = position;
    bytes.setRange(position, position + lengths[i], frames[i]);
    position += lengths[i];
  }
  bytes.setRange(position, position + moov.length, moov);
  return (bytes: bytes, offsets: offsets, lengths: lengths);
}

/// AVI (RIFF, little-endian): the headers in `hdrl`, every frame as a
/// `00dc` chunk in `movi`, and the `idx1` index of key frames at the end.
MjpegFile _avi(int width, int height, int fps, List<Uint8List> frames) {
  final count = frames.length;
  final lengths = Uint32List.fromList([for (final f in frames) f.length]);
  // Chunks start on even bytes, so odd frames get a byte of padding.
  final moviSize =
      4 + lengths.fold<int>(0, (sum, length) => sum + 8 + length + length % 2);
  final largest = lengths.fold<int>(0, (a, b) => a > b ? a : b);
  final buffer = largest + 8;

  const avihSize = 56, strhSize = 56, strfSize = 40;
  const strlSize = 4 + 8 + strhSize + 8 + strfSize;
  const hdrlSize = 4 + 8 + avihSize + 8 + strlSize;
  final idx1Size = 16 * count;
  final riffSize = 4 + 8 + hdrlSize + 8 + moviSize + 8 + idx1Size;

  final bytes = Uint8List(8 + riffSize);
  final view = ByteData.sublistView(bytes);
  var at = 0;
  void fourcc(String code) {
    bytes.setRange(at, at + 4, ascii.encode(code));
    at += 4;
  }

  void u32(int value) {
    view.setUint32(at, value, Endian.little);
    at += 4;
  }

  void u16(int value) {
    view.setUint16(at, value, Endian.little);
    at += 2;
  }

  fourcc('RIFF');
  u32(riffSize);
  fourcc('AVI ');

  fourcc('LIST');
  u32(hdrlSize);
  fourcc('hdrl');
  fourcc('avih');
  u32(avihSize);
  u32((1000000 / fps).round()); // microseconds per frame
  u32(largest * fps); // max bytes per second
  u32(0); // padding granularity
  u32(0x10); // AVIF_HASINDEX
  u32(count);
  u32(0); // initial frames
  u32(1); // streams
  u32(buffer);
  u32(width);
  u32(height);
  at += 16; // reserved

  fourcc('LIST');
  u32(strlSize);
  fourcc('strl');
  fourcc('strh');
  u32(strhSize);
  fourcc('vids');
  fourcc('MJPG');
  u32(0); // flags
  u16(0); // priority
  u16(0); // language
  u32(0); // initial frames
  u32(1); // scale…
  u32(fps); // …and rate: fps / 1 frames per second
  u32(0); // start
  u32(count); // length, in frames
  u32(buffer);
  u32(0xFFFFFFFF); // default quality
  u32(0); // sample size: varies
  u16(0);
  u16(0);
  u16(width);
  u16(height);
  fourcc('strf');
  u32(strfSize);
  u32(strfSize); // BITMAPINFOHEADER
  u32(width);
  u32(height);
  u16(1); // planes
  u16(24); // bits per pixel
  fourcc('MJPG');
  u32(width * height * 3);
  at += 16; // resolution and palette: none

  fourcc('LIST');
  u32(moviSize);
  final moviStart = at;
  fourcc('movi');
  final offsets = Uint32List(count);
  final chunkOffsets = Uint32List(count);
  for (var i = 0; i < count; i++) {
    chunkOffsets[i] = at - moviStart;
    fourcc('00dc');
    u32(lengths[i]);
    offsets[i] = at;
    bytes.setRange(at, at + lengths[i], frames[i]);
    at += lengths[i] + lengths[i] % 2;
  }

  fourcc('idx1');
  u32(idx1Size);
  for (var i = 0; i < count; i++) {
    fourcc('00dc');
    u32(0x10); // AVIIF_KEYFRAME
    u32(chunkOffsets[i]);
    u32(lengths[i]);
  }
  assert(at == bytes.length);
  return (bytes: bytes, offsets: offsets, lengths: lengths);
}

/// A QuickTime box (atom): its size, its type and [parts] back to back.
Uint8List _box(String type, List<Uint8List> parts) {
  final size = 8 + parts.fold<int>(0, (sum, part) => sum + part.length);
  final box = Uint8List(size);
  ByteData.sublistView(box).setUint32(0, size);
  box.setRange(4, 8, ascii.encode(type));
  var at = 8;
  for (final part in parts) {
    box.setRange(at, at + part.length, part);
    at += part.length;
  }
  return box;
}

Uint8List _u32(int value) =>
    Uint8List(4)..buffer.asByteData().setUint32(0, value);

Uint8List _u16(int value) =>
    Uint8List(2)..buffer.asByteData().setUint16(0, value);

Uint8List _u32s(Uint32List values) {
  final bytes = Uint8List(values.length * 4);
  final view = ByteData.sublistView(bytes);
  for (var i = 0; i < values.length; i++) {
    view.setUint32(i * 4, values[i]);
  }
  return bytes;
}

Uint8List _ascii(String text) => ascii.encode(text);

/// A length byte followed by [text].
Uint8List _pascal(String text) =>
    Uint8List.fromList([text.length, ...ascii.encode(text)]);

/// [_pascal], padded with zeros to [size] bytes.
Uint8List _fixedPascal(String text, int size) =>
    Uint8List(size)..setRange(0, text.length + 1, _pascal(text));

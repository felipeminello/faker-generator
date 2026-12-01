import 'dart:convert';
import 'dart:math';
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
  VideoFormat.mp4 => _mp4(width, height, fps, frames),
  VideoFormat.avi => _avi(width, height, fps, frames),
};

/// QuickTime: a small `ftyp`, every frame back to back in `mdat`, then the
/// `moov` that describes them as one chunk of "Photo - JPEG" samples.
MjpegFile _mov(int width, int height, int fps, List<Uint8List> frames) =>
    _isoFile(
      _box('ftyp', [_ascii('qt  '), _u32(0x20050300), _ascii('qt  ')]),
      frames,
      (firstFrame, lengths) =>
          _movMoov(width, height, fps, firstFrame, lengths),
    );

Uint8List _movMoov(
  int width,
  int height,
  int fps,
  int firstFrame,
  Uint32List lengths,
) {
  final count = lengths.length;
  final movieDuration = count * _movieTimescale ~/ fps;

  return _box('moov', [
    _box('mvhd', [
      _u32(0), // version and flags
      _u32(0), _u32(0), // created, modified
      _u32(_movieTimescale),
      _u32(movieDuration),
      _u32(0x00010000), // rate 1.0
      _u16(0x0100), // volume 1.0
      Uint8List(10),
      ..._matrix,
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
        ..._matrix,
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
}

/// MP4 (ISO base media): the same layout as [_mov], with the ISO flavour of
/// each box and the frames described as MPEG-4 visual samples of object
/// type 0x6C (JPEG), the way ffmpeg writes Motion JPEG in MP4.
MjpegFile _mp4(int width, int height, int fps, List<Uint8List> frames) =>
    _isoFile(
      _box('ftyp', [
        _ascii('isom'),
        _u32(0x200),
        _ascii('isom'),
        _ascii('iso2'),
        _ascii('mp41'),
      ]),
      frames,
      (firstFrame, lengths) =>
          _mp4Moov(width, height, fps, firstFrame, lengths),
    );

Uint8List _mp4Moov(
  int width,
  int height,
  int fps,
  int firstFrame,
  Uint32List lengths,
) {
  final count = lengths.length;
  final movieDuration = count * _movieTimescale ~/ fps;
  final dataSize = lengths.fold<int>(0, (sum, length) => sum + length);
  final largest = lengths.fold<int>(0, (a, b) => a > b ? a : b);
  final maxBitrate = min(largest * 8 * fps, 0xFFFFFFFF);
  final avgBitrate = count == 0
      ? 0
      : min(dataSize * 8 * fps ~/ count, 0xFFFFFFFF);

  return _box('moov', [
    _box('mvhd', [
      _u32(0), // version and flags
      _u32(0), _u32(0), // created, modified
      _u32(_movieTimescale),
      _u32(movieDuration),
      _u32(0x00010000), // rate 1.0
      _u16(0x0100), // volume 1.0
      Uint8List(10),
      ..._matrix,
      Uint8List(24), // pre-defined
      _u32(2), // next track id
    ]),
    _box('trak', [
      _box('tkhd', [
        _u32(0x00000003), // enabled, in movie
        _u32(0), _u32(0), // created, modified
        _u32(1), // track id
        _u32(0),
        _u32(movieDuration),
        Uint8List(8),
        _u16(0), _u16(0), _u16(0), _u16(0), // layer, group, volume
        ..._matrix,
        _u32(width << 16),
        _u32(height << 16),
      ]),
      _box('mdia', [
        _box('mdhd', [
          _u32(0),
          _u32(0), _u32(0), // created, modified
          _u32(fps), // timescale: one unit per frame
          _u32(count),
          _u16(0x55C4), // language: "und"
          _u16(0),
        ]),
        _box('hdlr', [
          _u32(0),
          _u32(0), // pre-defined
          _ascii('vide'),
          Uint8List(12),
          _cString('VideoHandler'),
        ]),
        _box('minf', [
          _box('vmhd', [_u32(1), Uint8List(8)]),
          _box('dinf', [
            _box('dref', [
              _u32(0),
              _u32(1),
              _box('url ', [_u32(1)]), // the data is in this file
            ]),
          ]),
          _box('stbl', [
            _box('stsd', [
              _u32(0),
              _u32(1),
              _box('mp4v', [
                Uint8List(6),
                _u16(1), // data reference
                Uint8List(16), // pre-defined and reserved
                _u16(width), _u16(height),
                _u32(0x00480000), _u32(0x00480000), // 72 dpi
                _u32(0),
                _u16(1), // frames per sample
                Uint8List(32), // compressor name: none
                _u16(24), // depth
                _u16(0xFFFF), // pre-defined
                _box('esds', [
                  _u32(0),
                  _descriptor(0x03, [
                    _u16(1), // ES id
                    Uint8List(1), // no dependencies, URL or OCR stream
                    _descriptor(0x04, [
                      Uint8List.fromList([
                        0x6C, // object type: JPEG
                        0x11, // stream type: visual
                      ]),
                      _u24(min(largest, 0xFFFFFF)), // decoding buffer
                      _u32(maxBitrate),
                      _u32(avgBitrate),
                    ]),
                    _descriptor(0x06, [
                      Uint8List.fromList([0x02]), // MP4 sync layer
                    ]),
                  ]),
                ]),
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
}

const _movieTimescale = 1000;

/// The identity transformation, in a movie or track header.
final _matrix = [
  _u32(0x00010000), _u32(0), _u32(0), //
  _u32(0), _u32(0x00010000), _u32(0),
  _u32(0), _u32(0), _u32(0x40000000),
];

/// QuickTime and MP4: [ftyp], every frame back to back in `mdat`, then the
/// `moov` that [moov] writes for the frames, given where the first one
/// starts and how long each is.
MjpegFile _isoFile(
  Uint8List ftyp,
  List<Uint8List> frames,
  Uint8List Function(int firstFrame, Uint32List lengths) moov,
) {
  final count = frames.length;
  final lengths = Uint32List.fromList([for (final f in frames) f.length]);
  final dataSize = lengths.fold<int>(0, (sum, length) => sum + length);
  final mdatStart = ftyp.length;
  final firstFrame = mdatStart + 8;
  final header = moov(firstFrame, lengths);

  final bytes = Uint8List(firstFrame + dataSize + header.length);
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
  bytes.setRange(position, position + header.length, header);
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

Uint8List _u24(int value) =>
    Uint8List.fromList([value >> 16 & 0xFF, value >> 8 & 0xFF, value & 0xFF]);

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

/// [text] and a terminating zero, as ISO boxes write names.
Uint8List _cString(String text) =>
    Uint8List.fromList([...ascii.encode(text), 0]);

/// An MPEG-4 descriptor (in `esds`): its [tag], its size in one byte (all of
/// these are short) and [parts] back to back.
Uint8List _descriptor(int tag, List<Uint8List> parts) {
  final size = parts.fold<int>(0, (sum, part) => sum + part.length);
  assert(size < 0x80);
  return Uint8List.fromList([tag, size, for (final part in parts) ...part]);
}

/// [_pascal], padded with zeros to [size] bytes.
Uint8List _fixedPascal(String text, int size) =>
    Uint8List(size)..setRange(0, text.length + 1, _pascal(text));

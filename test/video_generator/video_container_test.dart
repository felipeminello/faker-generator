import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:fake_generator/video_generator/data/video_container.dart';
import 'package:fake_generator/video_generator/data/video_format.dart';

import 'video_test_helpers.dart';

/// Stand-ins for JPEG frames: different sizes, odd ones included (AVI pads
/// them), each marked with its number.
final _frames = [
  for (var i = 0; i < 7; i++)
    Uint8List.fromList([0xFF, 0xD8, i, ...List.filled(10 + i, i), 0xFF, 0xD9]),
];

void main() {
  group('buildMjpegFile', () {
    for (final format in VideoFormat.values) {
      test('${format.name}: the offsets point at each frame', () {
        final file = buildMjpegFile(
          format,
          width: 64,
          height: 36,
          fps: 30,
          frames: _frames,
        );

        for (var i = 0; i < _frames.length; i++) {
          expect(
            file.bytes.sublist(
              file.offsets[i],
              file.offsets[i] + file.lengths[i],
            ),
            _frames[i],
          );
        }
      });
    }

    test('MOV: ftyp, then the frames in mdat, then moov', () {
      final file = buildMjpegFile(
        VideoFormat.mov,
        width: 640,
        height: 360,
        fps: 30,
        frames: _frames,
      );
      final bytes = file.bytes;
      final data = ByteData.sublistView(bytes);

      expect(movBoxes(bytes).map((box) => box.type), ['ftyp', 'mdat', 'moov']);
      expect(fourcc(bytes, 8), 'qt  ');
      final mdat = movBox(bytes, 'mdat');
      expect(file.offsets.first, mdat.start);
      expect(file.offsets.last + file.lengths.last, mdat.end);

      final mvhd = movBox(bytes, 'moov/mvhd');
      expect(data.getUint32(mvhd.start + 12), 1000, reason: 'timescale');
      expect(data.getUint32(mvhd.start + 16), 233, reason: '7 frames, ms');

      final tkhd = movBox(bytes, 'moov/trak/tkhd');
      expect(data.getUint32(tkhd.start + 76), 640 << 16);
      expect(data.getUint32(tkhd.start + 80), 360 << 16);

      final mdhd = movBox(bytes, 'moov/trak/mdia/mdhd');
      expect(data.getUint32(mdhd.start + 12), 30, reason: 'one unit a frame');
      expect(data.getUint32(mdhd.start + 16), 7);

      const stbl = 'moov/trak/mdia/minf/stbl';
      final stsd = movBox(bytes, '$stbl/stsd');
      expect(fourcc(bytes, stsd.start + 12), 'jpeg');
      expect(data.getUint16(stsd.start + 16 + 24), 640);
      expect(data.getUint16(stsd.start + 16 + 26), 360);

      final stsz = movBox(bytes, '$stbl/stsz');
      expect(data.getUint32(stsz.start + 8), 7);
      expect([
        for (var i = 0; i < 7; i++) data.getUint32(stsz.start + 12 + i * 4),
      ], file.lengths);

      final stco = movBox(bytes, '$stbl/stco');
      expect(data.getUint32(stco.start + 4), 1, reason: 'a single chunk');
      expect(data.getUint32(stco.start + 8), file.offsets.first);
    });

    test('MP4: ISO boxes, frames as MPEG-4 visual samples of JPEG', () {
      final file = buildMjpegFile(
        VideoFormat.mp4,
        width: 640,
        height: 360,
        fps: 30,
        frames: _frames,
      );
      final bytes = file.bytes;
      final data = ByteData.sublistView(bytes);

      expect(movBoxes(bytes).map((box) => box.type), ['ftyp', 'mdat', 'moov']);
      expect(fourcc(bytes, 8), 'isom');
      final mdat = movBox(bytes, 'mdat');
      expect(file.offsets.first, mdat.start);
      expect(file.offsets.last + file.lengths.last, mdat.end);

      final mvhd = movBox(bytes, 'moov/mvhd');
      expect(data.getUint32(mvhd.start + 16), 233, reason: '7 frames, ms');

      final tkhd = movBox(bytes, 'moov/trak/tkhd');
      expect(data.getUint32(tkhd.start + 76), 640 << 16);
      expect(data.getUint32(tkhd.start + 80), 360 << 16);

      final hdlr = movBox(bytes, 'moov/trak/mdia/hdlr');
      expect(data.getUint32(hdlr.start + 4), 0, reason: 'no QuickTime type');
      expect(fourcc(bytes, hdlr.start + 8), 'vide');
      expect(
        fourcc(
          bytes,
          movBox(bytes, 'moov/trak/mdia/minf/dinf/dref').start + 12,
        ),
        'url ',
      );

      const stbl = 'moov/trak/mdia/minf/stbl';
      final stsd = movBox(bytes, '$stbl/stsd');
      expect(fourcc(bytes, stsd.start + 12), 'mp4v');
      final entry = stsd.start + 16;
      expect(data.getUint16(entry + 24), 640);
      expect(data.getUint16(entry + 26), 360);
      expect(fourcc(bytes, entry + 78 + 4), 'esds');
      final es = entry + 78 + 12;
      expect(bytes[es], 0x03, reason: 'ES descriptor');
      expect(bytes[es + 5], 0x04, reason: 'decoder config');
      expect(bytes[es + 7], 0x6C, reason: 'object type: JPEG');

      final stsz = movBox(bytes, '$stbl/stsz');
      expect([
        for (var i = 0; i < 7; i++) data.getUint32(stsz.start + 12 + i * 4),
      ], file.lengths);
      final stco = movBox(bytes, '$stbl/stco');
      expect(data.getUint32(stco.start + 8), file.offsets.first);
    });

    test('AVI: RIFF headers, padded 00dc chunks and the idx1 index', () {
      final file = buildMjpegFile(
        VideoFormat.avi,
        width: 640,
        height: 360,
        fps: 30,
        frames: _frames,
      );
      final bytes = file.bytes;
      final data = ByteData.sublistView(bytes);
      int u32(int at) => data.getUint32(at, Endian.little);

      expect(fourcc(bytes, 0), 'RIFF');
      expect(u32(4), bytes.length - 8);
      expect(fourcc(bytes, 8), 'AVI ');
      expect(fourcc(bytes, 20), 'hdrl');
      expect(fourcc(bytes, 24), 'avih');
      expect(u32(32), 33333, reason: 'µs per frame');
      expect(u32(48), 7, reason: 'frames');
      expect([u32(64), u32(68)], [640, 360]);

      expect(fourcc(bytes, 88), 'LIST');
      expect(fourcc(bytes, 96), 'strl');
      const strh = 100;
      expect(fourcc(bytes, strh), 'strh');
      expect(fourcc(bytes, strh + 8), 'vids');
      expect(fourcc(bytes, strh + 12), 'MJPG');
      expect([u32(strh + 28), u32(strh + 32)], [1, 30], reason: 'scale, rate');

      for (var i = 0; i < _frames.length; i++) {
        final chunk = file.offsets[i] - 8;
        expect(fourcc(bytes, chunk), '00dc');
        expect(u32(chunk + 4), _frames[i].length);
        expect(chunk % 2, 0, reason: 'chunks start on even bytes');
      }

      final idx1 = bytes.length - 8 - 16 * _frames.length;
      expect(fourcc(bytes, idx1), 'idx1');
      final movi = file.offsets.first - 12;
      expect(fourcc(bytes, movi), 'movi');
      for (var i = 0; i < _frames.length; i++) {
        final entry = idx1 + 8 + i * 16;
        expect(fourcc(bytes, entry), '00dc');
        expect(u32(entry + 4), 0x10, reason: 'key frame');
        expect(movi + u32(entry + 8), file.offsets[i] - 8);
        expect(u32(entry + 12), _frames[i].length);
      }
    });
  });
}

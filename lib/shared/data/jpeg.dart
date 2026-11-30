import 'dart:typed_data';

/// Encodes [rgb] — row-major, three bytes per pixel (red, green, blue), no
/// padding between rows — as a [width]×[height] baseline JPEG.
///
/// Written by hand, like `encodePng`, so it runs without a Flutter engine (in
/// the isolates that draw a video, or in plain Dart tests). It is the classic
/// encoder of the JPEG standard: colors become luma plus two chroma channels
/// at half the resolution (4:2:0), each 8×8 block goes through a fast DCT
/// (Arai, Agui and Nakajima), the coefficients are quantized with the
/// standard tables scaled by [quality] (1..100, as in libjpeg) and written
/// with the standard Huffman tables of Annex K.
Uint8List encodeJpeg({
  required int width,
  required int height,
  required Uint8List rgb,
  int quality = 80,
}) {
  assert(width > 0 && height > 0 && width < 65536 && height < 65536);
  assert(rgb.length == width * height * 3);
  return _JpegEncoder(quality.clamp(1, 100)).encode(width, height, rgb);
}

/// The standard zigzag scan: the natural (row-major) index of each
/// coefficient, in the order they are written.
const _zigzagOrder = [
  0, 1, 8, 16, 9, 2, 3, 10, 17, 24, 32, 25, 18, 11, 4, 5, //
  12, 19, 26, 33, 40, 48, 41, 34, 27, 20, 13, 6, 7, 14, 21, 28,
  35, 42, 49, 56, 57, 50, 43, 36, 29, 22, 15, 23, 30, 37, 44, 51,
  58, 59, 52, 45, 38, 31, 39, 46, 53, 60, 61, 54, 47, 55, 62, 63,
];

/// Position in the zigzag scan of each natural index.
final _zigzagOf = () {
  final positions = Uint8List(64);
  for (var i = 0; i < 64; i++) {
    positions[_zigzagOrder[i]] = i;
  }
  return positions;
}();

/// Quantization tables of Annex K, in natural order, for quality 50.
const _lumaQuant = [
  16, 11, 10, 16, 24, 40, 51, 61, 12, 12, 14, 19, 26, 58, 60, 55, //
  14, 13, 16, 24, 40, 57, 69, 56, 14, 17, 22, 29, 51, 87, 80, 62,
  18, 22, 37, 56, 68, 109, 103, 77, 24, 35, 55, 64, 81, 104, 113, 92,
  49, 64, 78, 87, 103, 121, 120, 101, 72, 92, 95, 98, 112, 100, 103, 99,
];
const _chromaQuant = [
  17, 18, 24, 47, 99, 99, 99, 99, 18, 21, 26, 66, 99, 99, 99, 99, //
  24, 26, 56, 99, 99, 99, 99, 99, 47, 66, 99, 99, 99, 99, 99, 99,
  99, 99, 99, 99, 99, 99, 99, 99, 99, 99, 99, 99, 99, 99, 99, 99,
  99, 99, 99, 99, 99, 99, 99, 99, 99, 99, 99, 99, 99, 99, 99, 99,
];

/// Scale factors of the AAN DCT, folded into the quantization.
const _aanScale = [
  1.0, 1.387039845, 1.306562965, 1.175875602, //
  1.0, 0.785694958, 0.541196100, 0.275899379,
];

/// A Huffman table of Annex K: how many codes there are of each length
/// (1 to 16 bits) and the symbols they stand for, shortest code first.
class _HuffmanSpec {
  const _HuffmanSpec(this.counts, this.symbols);

  final List<int> counts;
  final List<int> symbols;
}

const _lumaDc = _HuffmanSpec(
  [0, 1, 5, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0],
  [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11],
);
const _chromaDc = _HuffmanSpec(
  [0, 3, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0],
  [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11],
);
const _lumaAc = _HuffmanSpec(
  [0, 2, 1, 3, 3, 2, 4, 3, 5, 5, 4, 4, 0, 0, 1, 0x7d],
  [
    0x01, 0x02, 0x03, 0x00, 0x04, 0x11, 0x05, 0x12, 0x21, 0x31, 0x41, 0x06, //
    0x13, 0x51, 0x61, 0x07, 0x22, 0x71, 0x14, 0x32, 0x81, 0x91, 0xa1, 0x08,
    0x23, 0x42, 0xb1, 0xc1, 0x15, 0x52, 0xd1, 0xf0, 0x24, 0x33, 0x62, 0x72,
    0x82, 0x09, 0x0a, 0x16, 0x17, 0x18, 0x19, 0x1a, 0x25, 0x26, 0x27, 0x28,
    0x29, 0x2a, 0x34, 0x35, 0x36, 0x37, 0x38, 0x39, 0x3a, 0x43, 0x44, 0x45,
    0x46, 0x47, 0x48, 0x49, 0x4a, 0x53, 0x54, 0x55, 0x56, 0x57, 0x58, 0x59,
    0x5a, 0x63, 0x64, 0x65, 0x66, 0x67, 0x68, 0x69, 0x6a, 0x73, 0x74, 0x75,
    0x76, 0x77, 0x78, 0x79, 0x7a, 0x83, 0x84, 0x85, 0x86, 0x87, 0x88, 0x89,
    0x8a, 0x92, 0x93, 0x94, 0x95, 0x96, 0x97, 0x98, 0x99, 0x9a, 0xa2, 0xa3,
    0xa4, 0xa5, 0xa6, 0xa7, 0xa8, 0xa9, 0xaa, 0xb2, 0xb3, 0xb4, 0xb5, 0xb6,
    0xb7, 0xb8, 0xb9, 0xba, 0xc2, 0xc3, 0xc4, 0xc5, 0xc6, 0xc7, 0xc8, 0xc9,
    0xca, 0xd2, 0xd3, 0xd4, 0xd5, 0xd6, 0xd7, 0xd8, 0xd9, 0xda, 0xe1, 0xe2,
    0xe3, 0xe4, 0xe5, 0xe6, 0xe7, 0xe8, 0xe9, 0xea, 0xf1, 0xf2, 0xf3, 0xf4,
    0xf5, 0xf6, 0xf7, 0xf8, 0xf9, 0xfa,
  ],
);
const _chromaAc = _HuffmanSpec(
  [0, 2, 1, 2, 4, 4, 3, 4, 7, 5, 4, 4, 0, 1, 2, 0x77],
  [
    0x00, 0x01, 0x02, 0x03, 0x11, 0x04, 0x05, 0x21, 0x31, 0x06, 0x12, 0x41, //
    0x51, 0x07, 0x61, 0x71, 0x13, 0x22, 0x32, 0x81, 0x08, 0x14, 0x42, 0x91,
    0xa1, 0xb1, 0xc1, 0x09, 0x23, 0x33, 0x52, 0xf0, 0x15, 0x62, 0x72, 0xd1,
    0x0a, 0x16, 0x24, 0x34, 0xe1, 0x25, 0xf1, 0x17, 0x18, 0x19, 0x1a, 0x26,
    0x27, 0x28, 0x29, 0x2a, 0x35, 0x36, 0x37, 0x38, 0x39, 0x3a, 0x43, 0x44,
    0x45, 0x46, 0x47, 0x48, 0x49, 0x4a, 0x53, 0x54, 0x55, 0x56, 0x57, 0x58,
    0x59, 0x5a, 0x63, 0x64, 0x65, 0x66, 0x67, 0x68, 0x69, 0x6a, 0x73, 0x74,
    0x75, 0x76, 0x77, 0x78, 0x79, 0x7a, 0x82, 0x83, 0x84, 0x85, 0x86, 0x87,
    0x88, 0x89, 0x8a, 0x92, 0x93, 0x94, 0x95, 0x96, 0x97, 0x98, 0x99, 0x9a,
    0xa2, 0xa3, 0xa4, 0xa5, 0xa6, 0xa7, 0xa8, 0xa9, 0xaa, 0xb2, 0xb3, 0xb4,
    0xb5, 0xb6, 0xb7, 0xb8, 0xb9, 0xba, 0xc2, 0xc3, 0xc4, 0xc5, 0xc6, 0xc7,
    0xc8, 0xc9, 0xca, 0xd2, 0xd3, 0xd4, 0xd5, 0xd6, 0xd7, 0xd8, 0xd9, 0xda,
    0xe2, 0xe3, 0xe4, 0xe5, 0xe6, 0xe7, 0xe8, 0xe9, 0xea, 0xf2, 0xf3, 0xf4,
    0xf5, 0xf6, 0xf7, 0xf8, 0xf9, 0xfa,
  ],
);

/// The code and its length in bits for each symbol of a [_HuffmanSpec].
class _HuffmanCodes {
  _HuffmanCodes(_HuffmanSpec spec) {
    var code = 0, next = 0;
    for (var length = 1; length <= 16; length++) {
      for (var i = 0; i < spec.counts[length - 1]; i++) {
        final symbol = spec.symbols[next++];
        codes[symbol] = code++;
        lengths[symbol] = length;
      }
      code <<= 1;
    }
  }

  final codes = Int32List(256);
  final lengths = Uint8List(256);
}

final _lumaDcCodes = _HuffmanCodes(_lumaDc);
final _lumaAcCodes = _HuffmanCodes(_lumaAc);
final _chromaDcCodes = _HuffmanCodes(_chromaDc);
final _chromaAcCodes = _HuffmanCodes(_chromaAc);

class _JpegEncoder {
  _JpegEncoder(int quality) {
    final scale = quality < 50 ? 5000 ~/ quality : 200 - quality * 2;
    int scaled(int value) => ((value * scale + 50) ~/ 100).clamp(1, 255);
    for (var i = 0; i < 64; i++) {
      _lumaTable[_zigzagOf[i]] = scaled(_lumaQuant[i]);
      _chromaTable[_zigzagOf[i]] = scaled(_chromaQuant[i]);
    }
    for (var row = 0, i = 0; row < 8; row++) {
      for (var column = 0; column < 8; column++, i++) {
        final aan = _aanScale[row] * _aanScale[column] * 8;
        _lumaFactors[i] = 1 / (_lumaTable[_zigzagOf[i]] * aan);
        _chromaFactors[i] = 1 / (_chromaTable[_zigzagOf[i]] * aan);
      }
    }
  }

  /// Quantization tables in zigzag order, as written in the file.
  final _lumaTable = Uint8List(64);
  final _chromaTable = Uint8List(64);

  /// What each DCT output (natural order) is multiplied by to quantize it.
  final _lumaFactors = Float64List(64);
  final _chromaFactors = Float64List(64);

  final _block = Float64List(64);
  final _coefficients = Int32List(64);

  late Uint8List _out;
  var _length = 0;
  var _bits = 0;
  var _bitCount = 0;

  Uint8List encode(int width, int height, Uint8List rgb) {
    // Smooth pictures land around a bit per pixel; the buffer grows if not.
    _out = Uint8List(width * height ~/ 4 + 1024);
    _writeHeaders(width, height);

    // The picture is padded to whole 16×16 MCUs by repeating its last row
    // and column, which keeps the padding from bleeding odd colors into the
    // edge blocks.
    final mcuColumns = (width + 15) >> 4, mcuRows = (height + 15) >> 4;
    final lumaWidth = mcuColumns * 16, lumaHeight = mcuRows * 16;
    final chromaWidth = lumaWidth >> 1, chromaHeight = lumaHeight >> 1;
    final luma = Float32List(lumaWidth * lumaHeight);
    final blue = Float32List(chromaWidth * chromaHeight);
    final red = Float32List(chromaWidth * chromaHeight);

    for (var y = 0, i = 0; y < lumaHeight; y++) {
      final row = (y < height ? y : height - 1) * width;
      for (var x = 0; x < lumaWidth; x++) {
        final p = (row + (x < width ? x : width - 1)) * 3;
        luma[i++] =
            0.299 * rgb[p] + 0.587 * rgb[p + 1] + 0.114 * rgb[p + 2] - 128;
      }
    }
    // Chroma is linear in the colors, so averaging each 2×2 square of pixels
    // first gives the subsampled value directly.
    for (var y = 0, i = 0; y < chromaHeight; y++) {
      final top = (y * 2 < height ? y * 2 : height - 1) * width;
      final bottom = (y * 2 + 1 < height ? y * 2 + 1 : height - 1) * width;
      for (var x = 0; x < chromaWidth; x++) {
        final left = (x * 2 < width ? x * 2 : width - 1) * 3;
        final right = (x * 2 + 1 < width ? x * 2 + 1 : width - 1) * 3;
        final r =
            rgb[top * 3 + left] +
            rgb[top * 3 + right] +
            rgb[bottom * 3 + left] +
            rgb[bottom * 3 + right];
        final g =
            rgb[top * 3 + left + 1] +
            rgb[top * 3 + right + 1] +
            rgb[bottom * 3 + left + 1] +
            rgb[bottom * 3 + right + 1];
        final b =
            rgb[top * 3 + left + 2] +
            rgb[top * 3 + right + 2] +
            rgb[bottom * 3 + left + 2] +
            rgb[bottom * 3 + right + 2];
        blue[i] = (-0.168736 * r - 0.331264 * g + 0.5 * b) * 0.25;
        red[i] = (0.5 * r - 0.418688 * g - 0.081312 * b) * 0.25;
        i++;
      }
    }

    var lumaDc = 0, blueDc = 0, redDc = 0;
    for (var my = 0; my < mcuRows; my++) {
      for (var mx = 0; mx < mcuColumns; mx++) {
        final origin = my * 16 * lumaWidth + mx * 16;
        for (final offset in [0, 8, 8 * lumaWidth, 8 * lumaWidth + 8]) {
          lumaDc = _encodeBlock(
            luma,
            origin + offset,
            lumaWidth,
            _lumaFactors,
            lumaDc,
            _lumaDcCodes,
            _lumaAcCodes,
          );
        }
        final chromaOrigin = my * 8 * chromaWidth + mx * 8;
        blueDc = _encodeBlock(
          blue,
          chromaOrigin,
          chromaWidth,
          _chromaFactors,
          blueDc,
          _chromaDcCodes,
          _chromaAcCodes,
        );
        redDc = _encodeBlock(
          red,
          chromaOrigin,
          chromaWidth,
          _chromaFactors,
          redDc,
          _chromaDcCodes,
          _chromaAcCodes,
        );
      }
    }

    // Pads the last byte with ones, as the standard asks.
    if (_bitCount > 0) _writeBits((1 << (8 - _bitCount)) - 1, 8 - _bitCount);
    _writeMarker(0xD9); // EOI
    return Uint8List.sublistView(_out, 0, _length);
  }

  /// Transforms, quantizes and writes the 8×8 block of [plane] whose top
  /// left is at [origin]; returns its DC, the next block's predictor.
  int _encodeBlock(
    Float32List plane,
    int origin,
    int stride,
    Float64List factors,
    int previousDc,
    _HuffmanCodes dcCodes,
    _HuffmanCodes acCodes,
  ) {
    final block = _block;
    for (var y = 0, i = 0; y < 8; y++) {
      final row = origin + y * stride;
      for (var x = 0; x < 8; x++) {
        block[i++] = plane[row + x];
      }
    }
    _forwardDct(block);

    final coefficients = _coefficients;
    for (var i = 0; i < 64; i++) {
      final value = block[i] * factors[i];
      coefficients[_zigzagOf[i]] = value > 0
          ? (value + 0.5).toInt()
          : (value - 0.5).toInt();
    }

    final dc = coefficients[0];
    final difference = dc - previousDc;
    if (difference == 0) {
      _writeBits(dcCodes.codes[0], dcCodes.lengths[0]);
    } else {
      final size = difference.abs().bitLength;
      _writeBits(dcCodes.codes[size], dcCodes.lengths[size]);
      _writeBits(_magnitude(difference, size), size);
    }

    var last = 63;
    while (last > 0 && coefficients[last] == 0) {
      last--;
    }
    var zeros = 0;
    for (var i = 1; i <= last; i++) {
      final value = coefficients[i];
      if (value == 0) {
        zeros++;
        continue;
      }
      while (zeros > 15) {
        _writeBits(acCodes.codes[0xF0], acCodes.lengths[0xF0]); // 16 zeros
        zeros -= 16;
      }
      final size = value.abs().bitLength;
      final symbol = (zeros << 4) | size;
      _writeBits(acCodes.codes[symbol], acCodes.lengths[symbol]);
      _writeBits(_magnitude(value, size), size);
      zeros = 0;
    }
    if (last < 63) _writeBits(acCodes.codes[0], acCodes.lengths[0]); // EOB
    return dc;
  }

  /// The [size] low bits that stand for [value]: itself when positive, its
  /// ones' complement when negative.
  static int _magnitude(int value, int size) =>
      value < 0 ? value + (1 << size) - 1 : value;

  /// The AAN forward DCT, in place, rows then columns. Its outputs are off by
  /// the [_aanScale] factors, which the quantization takes back out.
  static void _forwardDct(Float64List data) {
    for (var pass = 0; pass < 2; pass++) {
      // First the rows (consecutive values), then the columns (8 apart).
      final step = pass == 0 ? 1 : 8;
      final next = pass == 0 ? 8 : 1;
      for (var line = 0, o = 0; line < 8; line++, o += next) {
        final d0 = data[o], d1 = data[o + step], d2 = data[o + 2 * step];
        final d3 = data[o + 3 * step], d4 = data[o + 4 * step];
        final d5 = data[o + 5 * step], d6 = data[o + 6 * step];
        final d7 = data[o + 7 * step];

        final tmp0 = d0 + d7, tmp7 = d0 - d7;
        final tmp1 = d1 + d6, tmp6 = d1 - d6;
        final tmp2 = d2 + d5, tmp5 = d2 - d5;
        final tmp3 = d3 + d4, tmp4 = d3 - d4;

        // Even part.
        final tmp10 = tmp0 + tmp3, tmp13 = tmp0 - tmp3;
        final tmp11 = tmp1 + tmp2, tmp12 = tmp1 - tmp2;
        data[o] = tmp10 + tmp11;
        data[o + 4 * step] = tmp10 - tmp11;
        final z1 = (tmp12 + tmp13) * 0.707106781;
        data[o + 2 * step] = tmp13 + z1;
        data[o + 6 * step] = tmp13 - z1;

        // Odd part.
        final odd10 = tmp4 + tmp5, odd11 = tmp5 + tmp6, odd12 = tmp6 + tmp7;
        final z5 = (odd10 - odd12) * 0.382683433;
        final z2 = 0.541196100 * odd10 + z5;
        final z4 = 1.306562965 * odd12 + z5;
        final z3 = odd11 * 0.707106781;
        final z11 = tmp7 + z3, z13 = tmp7 - z3;
        data[o + 5 * step] = z13 + z2;
        data[o + 3 * step] = z13 - z2;
        data[o + step] = z11 + z4;
        data[o + 7 * step] = z11 - z4;
      }
    }
  }

  void _writeHeaders(int width, int height) {
    _writeMarker(0xD8); // SOI

    // JFIF APP0: version 1.1, no density, no thumbnail.
    _writeMarker(0xE0);
    _writeUint16(16);
    _writeBytes(const [0x4A, 0x46, 0x49, 0x46, 0, 1, 1, 0, 0, 1, 0, 1, 0, 0]);

    // DQT: the luma table (0) and the chroma table (1).
    _writeMarker(0xDB);
    _writeUint16(2 + 2 * 65);
    _writeByte(0);
    _writeBytes(_lumaTable);
    _writeByte(1);
    _writeBytes(_chromaTable);

    // SOF0: 8-bit baseline; luma sampled 2×2, the chroma channels 1×1.
    _writeMarker(0xC0);
    _writeUint16(17);
    _writeByte(8);
    _writeUint16(height);
    _writeUint16(width);
    _writeByte(3);
    _writeBytes(const [1, 0x22, 0, 2, 0x11, 1, 3, 0x11, 1]);

    // DHT: DC and AC tables for luma (0) and chroma (1).
    const tables = [
      (0x00, _lumaDc),
      (0x10, _lumaAc),
      (0x01, _chromaDc),
      (0x11, _chromaAc),
    ];
    _writeMarker(0xC4);
    var length = 2;
    for (final (_, spec) in tables) {
      length += 17 + spec.symbols.length;
    }
    _writeUint16(length);
    for (final (id, spec) in tables) {
      _writeByte(id);
      _writeBytes(spec.counts);
      _writeBytes(spec.symbols);
    }

    // SOS: the three channels, with their tables, over the whole spectrum.
    _writeMarker(0xDA);
    _writeUint16(12);
    _writeBytes(const [3, 1, 0x00, 2, 0x11, 3, 0x11, 0, 63, 0]);
  }

  /// Appends [length] bits of [code], most significant first. Each 0xFF
  /// byte of the entropy-coded data is followed by a 0x00, so decoders do
  /// not take it for a marker.
  void _writeBits(int code, int length) {
    _bits = (_bits << length) | code;
    _bitCount += length;
    while (_bitCount >= 8) {
      _bitCount -= 8;
      final byte = (_bits >> _bitCount) & 0xFF;
      _writeByte(byte);
      if (byte == 0xFF) _writeByte(0);
    }
    _bits &= (1 << _bitCount) - 1;
  }

  void _writeMarker(int marker) {
    _writeByte(0xFF);
    _writeByte(marker);
  }

  void _writeUint16(int value) {
    _writeByte(value >> 8);
    _writeByte(value & 0xFF);
  }

  void _writeBytes(List<int> bytes) {
    for (final byte in bytes) {
      _writeByte(byte);
    }
  }

  void _writeByte(int byte) {
    if (_length == _out.length) {
      _out = Uint8List(_out.length * 2)..setRange(0, _length, _out);
    }
    _out[_length++] = byte;
  }
}

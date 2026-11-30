import 'dart:math';
import 'dart:typed_data';

/// The timecode of frame [index] of a video at [fps] frames per second:
/// minutes, seconds and the frame within the second, as in "00:03.15".
String timecode(int index, int fps) {
  final seconds = index ~/ fps;
  String two(int value) => value.toString().padLeft(2, '0');
  return '${two(seconds ~/ 60)}:${two(seconds % 60)}.${two(index % fps)}';
}

/// Writes [text] (digits, ":" and ".") in white on a darkened box at the
/// bottom left of [rgb], a [width]×[height] picture with three bytes per
/// pixel.
///
/// A visible timecode lets whoever tests a player or an upload check that
/// the video plays, seeks and trims where it should. It is sized to the
/// shorter side of the picture, and left out when the picture is too small
/// to hold it.
void drawTimecode(Uint8List rgb, int width, int height, String text) {
  final dot = max(1, (min(width, height) / 160).round());
  final margin = 4 * dot;
  final boxWidth = (text.length * 6 + 3) * dot;
  final boxHeight = 11 * dot;
  if (boxWidth + 2 * margin > width || boxHeight + 2 * margin > height) return;

  final left = margin, top = height - margin - boxHeight;
  for (var y = top; y < top + boxHeight; y++) {
    for (var x = left; x < left + boxWidth; x++) {
      final i = (y * width + x) * 3;
      rgb[i] = rgb[i] * 3 ~/ 10;
      rgb[i + 1] = rgb[i + 1] * 3 ~/ 10;
      rgb[i + 2] = rgb[i + 2] * 3 ~/ 10;
    }
  }

  for (var c = 0; c < text.length; c++) {
    final glyph = _glyphs[text[c]];
    if (glyph == null) continue;
    final glyphLeft = left + (2 + c * 6) * dot;
    final glyphTop = top + 2 * dot;
    for (var row = 0; row < 7; row++) {
      for (var column = 0; column < 5; column++) {
        if (glyph[row][column] != '#') continue;
        for (var y = 0; y < dot; y++) {
          final start = ((glyphTop + row * dot + y) * width + glyphLeft) * 3;
          rgb.fillRange(
            start + column * dot * 3,
            start + (column + 1) * dot * 3,
            255,
          );
        }
      }
    }
  }
}

/// A 5×7 dot font for the characters of a timecode.
const _glyphs = {
  '0': [' ### ', '#   #', '#  ##', '# # #', '##  #', '#   #', ' ### '],
  '1': ['  #  ', ' ##  ', '  #  ', '  #  ', '  #  ', '  #  ', ' ### '],
  '2': [' ### ', '#   #', '    #', '   # ', '  #  ', ' #   ', '#####'],
  '3': ['#####', '   # ', '  #  ', '   # ', '    #', '#   #', ' ### '],
  '4': ['   # ', '  ## ', ' # # ', '#  # ', '#####', '   # ', '   # '],
  '5': ['#####', '#    ', '#### ', '    #', '    #', '#   #', ' ### '],
  '6': ['  ## ', ' #   ', '#    ', '#### ', '#   #', '#   #', ' ### '],
  '7': ['#####', '    #', '   # ', '  #  ', ' #   ', ' #   ', ' #   '],
  '8': [' ### ', '#   #', '#   #', ' ### ', '#   #', '#   #', ' ### '],
  '9': [' ### ', '#   #', '#   #', ' ####', '    #', '   # ', ' ##  '],
  ':': ['     ', ' ##  ', ' ##  ', '     ', ' ##  ', ' ##  ', '     '],
  '.': ['     ', '     ', '     ', '     ', '     ', ' ##  ', ' ##  '],
};

import '../../shared/data/portuguese_dates.dart';
import 'local_zone.dart';
import 'timestamp_formats.dart';
import 'timestamp_model.dart';

/// What [parseTimestamp] read: the instant, and how it was written.
class ParsedTimestamp {
  const ParsedTimestamp(this.instant, this.source, {this.offset, this.readIn});

  /// The instant, in UTC.
  final DateTime instant;

  final TimestampSource source;

  /// The offset written in a date (`Z`, `-03:00`, `GMT`...), if any.
  final Duration? offset;

  /// The zone a date without an offset was read in.
  final TimestampZone? readIn;
}

/// Reads a Unix timestamp or a date, the way it is usually pasted.
///
/// Numbers are told apart by their digits, as epochconverter.com does: up
/// to 11 are seconds, 12 to 14 milliseconds, 15 to 17 microseconds and 18 or
/// 19 nanoseconds. Seconds and milliseconds may have a fraction (`1700000000.5`,
/// the way Python's `time.time()` prints).
///
/// Dates may be written as ISO 8601 or SQL (`2026-11-27T13:30:00Z`,
/// `2026-11-27 10:30`), Brazilian (`27/11/2026 10:30:00`), long-form
/// Portuguese (`27 de novembro de 2026, às 10:30`), RFC 2822 / HTTP
/// (`Fri, 27 Nov 2026 13:30:00 GMT`) or JavaScript's `Date.toString()`
/// (`Fri Nov 27 2026 10:30:00 GMT-0300 (...)`) — every format the page
/// shows reads back. A date without an offset is read in [zone].
///
/// Quotes and a trailing comma around the value (copied from JSON or CSV)
/// are ignored. Throws a [TimestampFormatException] for anything else.
ParsedTimestamp parseTimestamp(
  String input, {
  required TimestampZone zone,
  required LocalZone localZone,
}) {
  final text = _clean(input);

  if (_number.firstMatch(text) case final match?) return _parseNumber(match);

  for (final read in _dateReaders) {
    final parts = read(text);
    if (parts != null) return _parseDate(parts, zone, localZone);
  }

  throw TimestampFormatException(
    'Não reconheci “$text”. Digite um timestamp Unix (1700000000) ou uma '
    'data, como 27/11/2026 10:30 ou 2026-11-27T13:30:00Z.',
  );
}

/// The largest distance from the epoch a [DateTime] holds: 100,000,000
/// days, in microseconds.
final _maxMicroseconds = BigInt.from(8640000000000000000);

final _number = RegExp(r'^([+-]?)(\d+)(?:[.,](\d+))?$');

String _clean(String input) {
  var text = input.trim();
  if (text.endsWith(',')) text = text.substring(0, text.length - 1).trimRight();
  if (text.length >= 2 &&
      const ['"', "'", '`'].contains(text[0]) &&
      text[text.length - 1] == text[0]) {
    text = text.substring(1, text.length - 1).trim();
  }
  return text;
}

ParsedTimestamp _parseNumber(RegExpMatch match) {
  final negative = match[1] == '-';
  final integer = match[2]!;
  final fraction = match[3] ?? '';
  final digits = integer.replaceFirst(RegExp('^0+'), '').length;

  final source = switch (digits) {
    <= 11 => TimestampSource.seconds,
    <= 14 => TimestampSource.milliseconds,
    <= 17 => TimestampSource.microseconds,
    <= 19 => TimestampSource.nanoseconds,
    _ => throw TimestampFormatException(
      'Número longo demais para um timestamp: tem $digits dígitos, e o mais '
      'longo, em nanossegundos, tem 19.',
    ),
  };

  var micros = BigInt.parse(integer);
  final fractionDigits = switch (source) {
    TimestampSource.seconds => 6,
    TimestampSource.milliseconds => 3,
    _ => 0,
  };
  if (source == TimestampSource.nanoseconds) {
    micros = micros ~/ BigInt.from(1000);
  } else if (fractionDigits > 0) {
    micros = micros * BigInt.from(10).pow(fractionDigits);
    if (fraction.isNotEmpty) {
      final padded = fraction.padRight(fractionDigits, '0');
      micros += BigInt.parse(padded.substring(0, fractionDigits));
    }
  }
  if (negative) micros = -micros;

  if (micros.abs() > _maxMicroseconds) {
    throw const TimestampFormatException(
      'Fora do intervalo de datas suportado (do ano -271821 ao 275760).',
    );
  }

  return ParsedTimestamp(
    DateTime.fromMicrosecondsSinceEpoch(micros.toInt(), isUtc: true),
    source,
  );
}

/// A date as written, before it is checked.
typedef _DateParts = ({
  int year,
  int month,
  int day,
  int hour,
  int minute,
  int second,
  String fraction,
  String? zone,
});

final _dateReaders = <_DateParts? Function(String)>[
  _readIso,
  _readBrazilian,
  _readLong,
  _readHttp,
  _readJavaScript,
];

/// `Z`, `UTC`, `GMT`, `+05:30`, `-0300`, `-03`.
const _zone = r'(Z|UTC|GMT|UT|[+-]\d{2}(?::?\d{2})?)';

/// `10:30`, `10:30:00`, `10:30:00.123`, and `10h30` in Portuguese.
const _time = r'(\d{1,2})(?::|h)(\d{2})(?::(\d{2})(?:[.,](\d{1,9}))?)?';

/// `2026-11-27`, `2026-11-27T10:30:00.000Z`, `2026-11-27 10:30:00-03:00`.
final _iso = RegExp(
  r'^(\d{4})-(\d{1,2})-(\d{1,2})'
  r'(?:(?:T|\s+)(\d{1,2}):(\d{2})(?::(\d{2})(?:[.,](\d{1,9}))?)?)?'
  '\\s*$_zone?\$',
  caseSensitive: false,
);

/// `27/11/2026`, `27/11/2026 10:30`, `27/11/2026, às 10:30:00`.
final _brazilian = RegExp(
  r'^(\d{1,2})/(\d{1,2})/(\d{4})'
  '(?:(?:\\s*,\\s*|\\s+)(?:(?:às|as|-)\\s+)?$_time)?'
  '\\s*$_zone?\$',
  caseSensitive: false,
);

/// `sexta-feira, 27 de novembro de 2026, às 10:30:00`, `1º de janeiro de
/// 2026`. Matched against the lowercased text.
final _long = RegExp(
  r'^(?:[a-zà-ü-]+,?\s+)?(\d{1,2})[º°o]?\s+de\s+([a-zà-ü]+)\s+de\s+(\d{4})'
  '(?:(?:\\s*,\\s*|\\s+)(?:(?:às|as)\\s+)?$_time)?'
  '\\s*${_zone.toLowerCase()}?\$',
);

/// `Fri, 27 Nov 2026 13:30:00 GMT`, `27 Nov 2026 10:30 -0300`.
final _http = RegExp(
  r'^(?:[a-z]{3},?\s+)?(\d{1,2})\s+([a-z]{3})\s+(\d{4})\s+'
  r'(\d{1,2}):(\d{2})(?::(\d{2})(?:\.(\d{1,9}))?)?'
  '\\s*$_zone?\$',
  caseSensitive: false,
);

/// `Fri Nov 27 2026 10:30:00 GMT-0300 (Horário Padrão de Brasília)`, and
/// `Nov 27, 2026`.
final _javaScript = RegExp(
  r'^(?:[a-z]{3},?\s+)?([a-z]{3})\s+(\d{1,2}),?\s+(\d{4})'
  r'(?:\s+(\d{1,2}):(\d{2})(?::(\d{2})(?:\.(\d{1,9}))?)?)?'
  r'\s*(?:(?:GMT|UTC)?([+-]\d{2}:?\d{2})|(GMT|UTC|Z))?'
  r'(?:\s*\(.*\))?$',
  caseSensitive: false,
);

_DateParts _parts(
  int year,
  int month,
  int day,
  RegExpMatch match,
  int timeGroup, {
  String? zone,
}) => (
  year: year,
  month: month,
  day: day,
  hour: int.parse(match[timeGroup] ?? '0'),
  minute: int.parse(match[timeGroup + 1] ?? '0'),
  second: int.parse(match[timeGroup + 2] ?? '0'),
  fraction: match[timeGroup + 3] ?? '',
  zone: zone ?? match[timeGroup + 4],
);

_DateParts? _readIso(String text) {
  final m = _iso.firstMatch(text);
  if (m == null) return null;
  return _parts(int.parse(m[1]!), int.parse(m[2]!), int.parse(m[3]!), m, 4);
}

_DateParts? _readBrazilian(String text) {
  final m = _brazilian.firstMatch(text);
  if (m == null) return null;
  return _parts(int.parse(m[3]!), int.parse(m[2]!), int.parse(m[1]!), m, 4);
}

_DateParts? _readLong(String text) {
  final m = _long.firstMatch(text.toLowerCase());
  if (m == null) return null;
  final name = _fold(m[2]!);
  final month = monthNames.indexWhere((month) => _fold(month) == name) + 1;
  if (month == 0) {
    throw TimestampFormatException('Não reconheci o mês “${m[2]}”.');
  }
  return _parts(int.parse(m[3]!), month, int.parse(m[1]!), m, 4);
}

_DateParts? _readHttp(String text) {
  final m = _http.firstMatch(text);
  if (m == null) return null;
  return _parts(int.parse(m[3]!), _englishMonth(m[2]!), int.parse(m[1]!), m, 4);
}

_DateParts? _readJavaScript(String text) {
  final m = _javaScript.firstMatch(text);
  if (m == null) return null;
  return _parts(
    int.parse(m[3]!),
    _englishMonth(m[1]!),
    int.parse(m[2]!),
    m,
    4,
    zone: m[8] ?? m[9],
  );
}

int _englishMonth(String name) {
  final index = englishMonths.indexWhere(
    (month) => month.toLowerCase() == name.toLowerCase(),
  );
  if (index < 0) {
    throw TimestampFormatException(
      'Não reconheci o mês “$name”: use Jan, Feb, Mar, Apr, May, Jun, Jul, '
      'Aug, Sep, Oct, Nov ou Dec.',
    );
  }
  return index + 1;
}

/// [text] without the accents Portuguese month names may carry.
String _fold(String text) => text
    .replaceAll('ç', 'c')
    .replaceAll(RegExp('[áàâã]'), 'a')
    .replaceAll(RegExp('[éê]'), 'e')
    .replaceAll('í', 'i')
    .replaceAll(RegExp('[óôõ]'), 'o')
    .replaceAll('ú', 'u');

ParsedTimestamp _parseDate(
  _DateParts parts,
  TimestampZone zone,
  LocalZone localZone,
) {
  final (:year, :month, :day, :hour, :minute, :second, :fraction, zone: raw) =
      parts;

  if (month < 1 || month > 12) {
    throw TimestampFormatException('O mês $month não existe: use de 1 a 12.');
  }
  final daysInMonth = DateTime.utc(year, month + 1, 0).day;
  if (day < 1 || day > daysInMonth) {
    throw TimestampFormatException(
      'O dia $day não existe em ${monthNames[month - 1]} de $year, que tem '
      '$daysInMonth dias.',
    );
  }
  if (hour > 23) {
    throw TimestampFormatException('Hora $hour inválida: use de 0 a 23.');
  }
  if (minute > 59) {
    throw TimestampFormatException('Minuto $minute inválido: use de 0 a 59.');
  }
  if (second > 59) {
    throw TimestampFormatException('Segundo $second inválido: use de 0 a 59.');
  }

  final micros = fraction.isEmpty
      ? 0
      : int.parse(fraction.padRight(6, '0').substring(0, 6));
  final wall = DateTime.utc(year, month, day, hour, minute, second, 0, micros);
  final offset = _offset(raw);

  if (offset != null) {
    return ParsedTimestamp(
      wall.subtract(offset),
      TimestampSource.date,
      offset: offset,
    );
  }
  return ParsedTimestamp(
    zone == TimestampZone.utc ? wall : localZone.instantOf(wall),
    TimestampSource.date,
    readIn: zone,
  );
}

Duration? _offset(String? raw) {
  if (raw == null) return null;
  if (const {'Z', 'UTC', 'GMT', 'UT'}.contains(raw.toUpperCase())) {
    return Duration.zero;
  }

  final m = RegExp(r'^([+-])(\d{2}):?(\d{2})?$').firstMatch(raw)!;
  final hours = int.parse(m[2]!);
  final minutes = int.parse(m[3] ?? '0');
  if (hours > 18 || minutes > 59) {
    throw TimestampFormatException(
      'Fuso horário $raw inválido: use de -18:00 a +18:00.',
    );
  }
  final offset = Duration(hours: hours, minutes: minutes);
  return m[1] == '-' ? -offset : offset;
}

import 'local_zone.dart';
import 'timestamp_formats.dart';
import 'timestamp_model.dart';
import 'timestamp_parser.dart';

/// Converts Unix timestamps to dates and back.
///
/// Pure apart from the [clock] (for "now" and the relative time) and the
/// [localZone]; tests pin both.
class TimestampRepository {
  TimestampRepository({
    DateTime Function()? clock,
    this.localZone = const LocalZone.system(),
  }) : _clock = clock ?? DateTime.now;

  final DateTime Function() _clock;

  /// The zone shown as "local" and used for dates typed without an offset.
  final LocalZone localZone;

  /// The current time, cut to the whole second.
  TimestampNow now() {
    final millis = _clock().millisecondsSinceEpoch;
    final instant = DateTime.fromMillisecondsSinceEpoch(
      millis - millis % 1000,
      isUtc: true,
    );
    final wall = localZone.wallTimeOf(instant);
    return TimestampNow(
      instant: instant,
      localWallTime: wall,
      local: formatBrazilian(wall),
    );
  }

  /// Reads [input] (see [parseTimestamp]) and writes the instant in every
  /// format; the relative one is measured from [now], or from the clock.
  ///
  /// Throws a [TimestampFormatException] when [input] is not a timestamp or
  /// a date.
  TimestampModel convert(
    String input, {
    TimestampZone zone = TimestampZone.local,
    DateTime? now,
  }) {
    final parsed = parseTimestamp(input, zone: zone, localZone: localZone);
    final instant = parsed.instant;
    final offset = localZone.offsetAt(instant);
    final wall = localZone.wallTimeOf(instant);
    final zoneLabel = formatZone(offset, localZone.nameAt(instant));
    final micros = instant.microsecondsSinceEpoch;
    final reference = now ?? _clock();

    return TimestampModel(
      instant: instant,
      source: parsed.source,
      interpretation: _interpretation(parsed),
      localWallTime: wall,
      localZoneLabel: zoneLabel,
      readIn: parsed.readIn,
      unix: [
        TimestampFormat('Segundos', '${_floorDiv(micros, 1000000)}'),
        TimestampFormat('Milissegundos', '${_floorDiv(micros, 1000)}'),
        TimestampFormat('Microssegundos', '$micros'),
      ],
      dates: [
        TimestampFormat(
          'Horário local',
          formatBrazilian(wall),
          note: zoneLabel,
        ),
        TimestampFormat('UTC', formatBrazilian(instant)),
        TimestampFormat(
          'Por extenso',
          formatLong(wall),
          note: 'horário local',
          prose: true,
        ),
        TimestampFormat(
          'Em relação a agora',
          formatRelative(instant, reference),
          note: formatExactDifference(instant, reference),
          prose: true,
        ),
        TimestampFormat('ISO 8601 (UTC)', instant.toIso8601String()),
        TimestampFormat('ISO 8601 (local)', formatIsoWithOffset(wall, offset)),
        TimestampFormat('SQL (UTC)', formatSql(instant)),
        TimestampFormat('HTTP (RFC 7231)', formatHttp(instant)),
        TimestampFormat(
          'Calendário',
          formatCalendar(wall),
          note: 'horário local',
          prose: true,
        ),
      ],
    );
  }

  /// [wallTime], picked on the local clock, as the text field shows a date.
  String inputFor(DateTime wallTime) => formatBrazilian(
    DateTime.utc(
      wallTime.year,
      wallTime.month,
      wallTime.day,
      wallTime.hour,
      wallTime.minute,
      wallTime.second,
    ),
  );

  String _interpretation(ParsedTimestamp parsed) {
    if (parsed.source.isNumber) return parsed.source.description;
    final offset = parsed.offset;
    if (offset == Duration.zero) return 'Data em UTC';
    if (offset != null) return 'Data com fuso UTC${formatOffset(offset)}';
    return parsed.readIn == TimestampZone.utc
        ? 'Data sem fuso horário, lida como UTC'
        : 'Data sem fuso horário, lida no horário local';
  }

  /// Division rounding down, so that -0.5 s is -1 s, as Unix counts it.
  static int _floorDiv(int value, int divisor) =>
      (value - value % divisor) ~/ divisor;
}

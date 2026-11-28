import 'package:flutter/foundation.dart';

/// Inputs the empty page offers to try, one of each kind.
const timestampExamples = <String>[
  '1700000000',
  '1700000000000',
  '27/11/2026 10:30',
  '2026-11-27T13:30:00Z',
  'Fri, 27 Nov 2026 13:30:00 GMT',
];

/// How a date typed without an offset ("27/11/2026 10:30") is read.
enum TimestampZone {
  /// In the device's time zone.
  local('Horário local'),

  /// As UTC.
  utc('UTC');

  const TimestampZone(this.label);

  final String label;
}

/// What the converter recognized in the input.
enum TimestampSource {
  seconds('Timestamp Unix em segundos'),
  milliseconds('Timestamp Unix em milissegundos'),
  microseconds('Timestamp Unix em microssegundos'),
  nanoseconds('Timestamp Unix em nanossegundos (precisão de microssegundos)'),
  date('Data');

  const TimestampSource(this.description);

  /// Shown under the text field.
  final String description;

  bool get isNumber => this != date;
}

/// One way of writing the instant: a labeled value with its own copy button.
@immutable
class TimestampFormat {
  const TimestampFormat(
    this.label,
    this.value, {
    this.note,
    this.prose = false,
  });

  final String label;

  /// What the copy button copies.
  final String value;

  /// A remark shown under the value (the zone, the exact difference...).
  final String? note;

  /// Whether [value] is a sentence ("há 3 dias") rather than a code to
  /// paste somewhere, which the page sets in monospace.
  final bool prose;

  @override
  bool operator ==(Object other) =>
      other is TimestampFormat &&
      other.label == label &&
      other.value == value &&
      other.note == note &&
      other.prose == prose;

  @override
  int get hashCode => Object.hash(label, value, note, prose);

  @override
  String toString() => '$label: $value${note == null ? '' : ' ($note)'}';
}

/// The instant the input stands for, written every way the page offers.
@immutable
class TimestampModel {
  const TimestampModel({
    required this.instant,
    required this.source,
    required this.interpretation,
    required this.localWallTime,
    required this.localZoneLabel,
    required this.unix,
    required this.dates,
    this.readIn,
  });

  /// The instant, in UTC.
  final DateTime instant;

  final TimestampSource source;

  /// What was recognized, in a sentence for the helper text ("Timestamp Unix
  /// em milissegundos", "Data com fuso UTC-03:00").
  final String interpretation;

  /// [instant] on the local clock, as a UTC [DateTime] holding the wall
  /// fields (the date picker opens on it).
  final DateTime localWallTime;

  /// The local zone at [instant], as in "UTC-03:00 (BRT)".
  final String localZoneLabel;

  /// Seconds, milliseconds and microseconds since the epoch.
  final List<TimestampFormat> unix;

  /// The date and time, in the local zone, in UTC and in standard formats.
  final List<TimestampFormat> dates;

  /// For a date typed without an offset, the zone it was read in; `null`
  /// otherwise, and then the page offers no choice of zone.
  final TimestampZone? readIn;

  @override
  bool operator ==(Object other) =>
      other is TimestampModel &&
      other.instant == instant &&
      other.source == source &&
      other.interpretation == interpretation &&
      other.localZoneLabel == localZoneLabel &&
      other.readIn == readIn &&
      listEquals(other.unix, unix) &&
      listEquals(other.dates, dates);

  @override
  int get hashCode => Object.hash(
    instant,
    source,
    interpretation,
    localZoneLabel,
    readIn,
    Object.hashAll(unix),
    Object.hashAll(dates),
  );

  @override
  String toString() => 'TimestampModel($instant, ${source.name})';
}

/// The current time, for the live clock at the top of the page.
@immutable
class TimestampNow {
  const TimestampNow({
    required this.instant,
    required this.localWallTime,
    required this.local,
  });

  /// Now, in UTC, cut to the whole second.
  final DateTime instant;

  /// [instant] on the local clock (see [TimestampModel.localWallTime]).
  final DateTime localWallTime;

  /// [instant] on the local clock, as in "27/11/2026 10:30:00".
  final String local;

  /// Seconds since the epoch.
  int get seconds => instant.millisecondsSinceEpoch ~/ 1000;

  @override
  bool operator ==(Object other) =>
      other is TimestampNow && other.instant == instant && other.local == local;

  @override
  int get hashCode => Object.hash(instant, local);
}

/// Why the input is neither a timestamp nor a date the converter reads.
@immutable
class TimestampFormatException implements Exception {
  const TimestampFormatException(this.message);

  /// In Portuguese, shown under the text field.
  final String message;

  @override
  bool operator ==(Object other) =>
      other is TimestampFormatException && other.message == message;

  @override
  int get hashCode => message.hashCode;

  @override
  String toString() => 'TimestampFormatException: $message';
}

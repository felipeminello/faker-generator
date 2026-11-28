part of 'timestamp_bloc.dart';

/// State of the timestamp converter: what is typed, what it means, and the
/// current time.
///
/// Like `CronState`, a single class carries everything. The empty state is
/// [input] being blank; otherwise exactly one of [timestamp] (recognized)
/// and [error] (not recognized) is set.
class TimestampState {
  const TimestampState({
    this.input = '',
    this.zone = TimestampZone.local,
    this.timestamp,
    this.error,
    this.now,
  });

  /// The text as typed, so the field and the state never disagree.
  final String input;

  /// How a date without an offset is read. Kept while the text changes, so
  /// the choice sticks for the next date.
  final TimestampZone zone;

  final TimestampModel? timestamp;

  final TimestampFormatException? error;

  /// The current time, while the clock runs (`null` before it starts).
  final TimestampNow? now;

  /// Whether there is something to clear.
  bool get hasInput => input.trim().isNotEmpty;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TimestampState &&
          other.input == input &&
          other.zone == zone &&
          other.timestamp == timestamp &&
          other.error == error &&
          other.now == now);

  @override
  int get hashCode => Object.hash(input, zone, timestamp, error, now);

  @override
  String toString() =>
      'TimestampState("$input", ${zone.name}, timestamp: $timestamp, '
      'error: $error)';
}

/// The time zone the converter calls "local": the one dates are shown in, and
/// the one a date typed without an offset is read in.
///
/// [LocalZone.system] is the device's zone, with its whole history (an old
/// timestamp gets the offset that applied then, daylight saving included).
/// Tests pin a [LocalZone.fixed] one, so the expected strings do not depend
/// on where they run.
abstract class LocalZone {
  const LocalZone();

  const factory LocalZone.system() = _SystemZone;

  const factory LocalZone.fixed(Duration offset, {String name}) = _FixedZone;

  /// The zone's offset from UTC at [instant].
  Duration offsetAt(DateTime instant);

  /// The zone's name at [instant] as the system reports it ("-03", "BRT",
  /// "E. South America Standard Time").
  String nameAt(DateTime instant);

  /// The instant at which this zone's clocks show [wallTime], a UTC
  /// [DateTime] that only carries the wall-clock fields.
  DateTime instantOf(DateTime wallTime);

  /// [instant] as this zone's clocks show it, in a UTC [DateTime] so that no
  /// other conversion sneaks in.
  DateTime wallTimeOf(DateTime instant) =>
      instant.toUtc().add(offsetAt(instant));
}

class _SystemZone extends LocalZone {
  const _SystemZone();

  @override
  Duration offsetAt(DateTime instant) => instant.toLocal().timeZoneOffset;

  @override
  String nameAt(DateTime instant) => instant.toLocal().timeZoneName;

  @override
  DateTime instantOf(DateTime wallTime) => DateTime(
    wallTime.year,
    wallTime.month,
    wallTime.day,
    wallTime.hour,
    wallTime.minute,
    wallTime.second,
    wallTime.millisecond,
    wallTime.microsecond,
  ).toUtc();
}

class _FixedZone extends LocalZone {
  const _FixedZone(this.offset, {this.name = ''});

  final Duration offset;
  final String name;

  @override
  Duration offsetAt(DateTime instant) => offset;

  @override
  String nameAt(DateTime instant) => name;

  @override
  DateTime instantOf(DateTime wallTime) => wallTime.subtract(offset);
}

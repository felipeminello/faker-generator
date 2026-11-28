/// The ways the converter writes an instant: Brazilian, long-form
/// Portuguese, ISO 8601, SQL, HTTP, and relative to now.
///
/// The functions taking a `wall` [DateTime] expect a UTC one holding the
/// wall-clock fields of the zone being shown (see `LocalZone.wallTimeOf`),
/// so that no conversion of the device sneaks in.
library;

import '../../shared/data/portuguese_dates.dart';

/// English abbreviations, as RFC 7231 (HTTP) and JavaScript write them.
const englishMonths = <String>[
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

/// `DateTime.weekday` order: Monday is 1.
const _englishWeekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

/// "27/11/2026 10:30:00", with ",123" (or ",123456") when the instant has a
/// fraction of a second.
String formatBrazilian(DateTime wall) =>
    '${twoDigits(wall.day)}/${twoDigits(wall.month)}/${_year(wall.year)} '
    '${_clock(wall)}${_fraction(wall, ',')}';

/// "sexta-feira, 27 de novembro de 2026, às 10:30:00".
String formatLong(DateTime wall) {
  final day = wall.day == 1 ? '1º' : '${wall.day}';
  return '${_weekdayName(wall)}, $day de ${monthNames[wall.month - 1]} de '
      '${wall.year}, às ${_clock(wall)}${_fraction(wall, ',')}';
}

/// "2026-11-27T10:30:00.000-03:00".
String formatIsoWithOffset(DateTime wall, Duration offset) {
  final iso = wall.toIso8601String();
  return '${iso.substring(0, iso.length - 1)}${formatOffset(offset)}';
}

/// "2026-11-27 13:30:00", as SQL `DATETIME`/`TIMESTAMP` literals take it.
String formatSql(DateTime utc) =>
    '${_year(utc.year)}-${twoDigits(utc.month)}-${twoDigits(utc.day)} '
    '${_clock(utc)}${_fraction(utc, '.')}';

/// "Fri, 27 Nov 2026 13:30:00 GMT" (RFC 7231's HTTP-date, also valid
/// RFC 2822).
String formatHttp(DateTime utc) =>
    '${_englishWeekdays[utc.weekday - 1]}, ${twoDigits(utc.day)} '
    '${englishMonths[utc.month - 1]} ${_year(utc.year)} ${_clock(utc)} GMT';

/// "-03:00", "+05:30", "+00:00".
String formatOffset(Duration offset) {
  final minutes = offset.inMinutes.abs();
  final sign = offset.isNegative ? '-' : '+';
  return '$sign${twoDigits(minutes ~/ 60)}:${twoDigits(minutes % 60)}';
}

/// "UTC-03:00", followed by the zone's name when the system gives a real one
/// ("UTC-03:00 (BRT)") rather than the offset again ("-03").
String formatZone(Duration offset, String name) {
  final label = 'UTC${formatOffset(offset)}';
  final hasName =
      name.contains(RegExp('[A-Za-z]')) && !{'UTC', 'GMT'}.contains(name);
  return hasName ? '$label ($name)' : label;
}

/// "há 3 dias", "daqui a 2 horas", "agora": the largest whole unit between
/// [instant] and [now].
String formatRelative(DateTime instant, DateTime now) {
  final seconds = instant.difference(now).inSeconds;
  if (seconds == 0) return 'agora';

  final abs = seconds.abs();
  final String amount;
  if (abs < 60) {
    amount = _count(abs, 'segundo', 'segundos');
  } else if (abs < 3600) {
    amount = _count(abs ~/ 60, 'minuto', 'minutos');
  } else if (abs < 86400) {
    amount = _count(abs ~/ 3600, 'hora', 'horas');
  } else if (abs < _secondsPerMonth) {
    amount = _count(abs ~/ 86400, 'dia', 'dias');
  } else if (abs < _secondsPerYear) {
    amount = _count(abs ~/ _secondsPerMonth, 'mês', 'meses');
  } else {
    amount = _count(abs ~/ _secondsPerYear, 'ano', 'anos');
  }
  return seconds < 0 ? 'há $amount' : 'daqui a $amount';
}

/// "3 d 4 h 12 min 5 s" between [instant] and [now], or `null` under a
/// minute, when [formatRelative] already says it exactly.
String? formatExactDifference(DateTime instant, DateTime now) {
  final abs = instant.difference(now).inSeconds.abs();
  if (abs < 60) return null;

  final parts = [
    if (abs >= 86400) '${abs ~/ 86400} d',
    if (abs % 86400 >= 3600) '${abs % 86400 ~/ 3600} h',
    if (abs % 3600 >= 60) '${abs % 3600 ~/ 60} min',
    if (abs % 60 > 0) '${abs % 60} s',
  ];
  return 'diferença exata: ${parts.join(' ')}';
}

/// "Sexta-feira · dia 331 do ano · semana ISO 2026-W48".
String formatCalendar(DateTime wall) {
  final date = DateTime.utc(wall.year, wall.month, wall.day);
  final dayOfYear = date.difference(DateTime.utc(wall.year)).inDays + 1;
  final (weekYear, week) = isoWeek(date);
  final weekday = _weekdayName(wall);
  return '${weekday[0].toUpperCase()}${weekday.substring(1)} · '
      'dia $dayOfYear do ano · semana ISO $weekYear-W${twoDigits(week)}';
}

/// The ISO 8601 week of [date] and the year it belongs to: weeks start on
/// Monday, and week 1 is the one holding the year's first Thursday, so the
/// last days of December can fall in week 1 of the next year.
(int, int) isoWeek(DateTime date) {
  final day = DateTime.utc(date.year, date.month, date.day);
  final dayOfYear = day.difference(DateTime.utc(date.year)).inDays + 1;
  final week = (dayOfYear - day.weekday + 10) ~/ 7;
  if (week < 1) return (date.year - 1, _isoWeeksIn(date.year - 1));
  if (week > _isoWeeksIn(date.year)) return (date.year + 1, 1);
  return (date.year, week);
}

/// 53 for years starting on a Thursday, and leap years starting on a
/// Wednesday; 52 otherwise.
int _isoWeeksIn(int year) {
  int p(int y) => (y + y ~/ 4 - y ~/ 100 + y ~/ 400) % 7;
  return p(year) == 4 || p(year - 1) == 3 ? 53 : 52;
}

/// An average Gregorian month and year, in seconds.
const _secondsPerMonth = 2629746;
const _secondsPerYear = 31556952;

String _count(int value, String singular, String plural) =>
    '$value ${value == 1 ? singular : plural}';

String _weekdayName(DateTime wall) => weekdayNames[wall.weekday % 7];

String _year(int year) => year < 0
    ? '-${(-year).toString().padLeft(4, '0')}'
    : year.toString().padLeft(4, '0');

String _clock(DateTime time) =>
    '${twoDigits(time.hour)}:${twoDigits(time.minute)}:'
    '${twoDigits(time.second)}';

/// The fraction of a second after [separator]: three digits, or six when
/// there are microseconds; nothing on a whole second.
String _fraction(DateTime time, String separator) {
  if (time.millisecond == 0 && time.microsecond == 0) return '';
  final millis = time.millisecond.toString().padLeft(3, '0');
  if (time.microsecond == 0) return '$separator$millis';
  return '$separator$millis${time.microsecond.toString().padLeft(3, '0')}';
}

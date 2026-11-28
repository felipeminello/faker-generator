import 'package:fake_generator/timestamp/data/local_zone.dart';
import 'package:fake_generator/timestamp/data/timestamp_formats.dart';
import 'package:fake_generator/timestamp/data/timestamp_model.dart';
import 'package:fake_generator/timestamp/data/timestamp_repository.dart';
import 'package:flutter_test/flutter_test.dart';

/// 2023-11-14 22:13:20 UTC, a Tuesday.
const _epoch1700 = 1700000000;

void main() {
  // Brasília, pinned so the "local" strings do not depend on the machine.
  final repository = TimestampRepository(
    clock: () => DateTime.utc(2023, 11, 17, 22, 13, 20),
    localZone: const LocalZone.fixed(Duration(hours: -3), name: '-03'),
  );

  TimestampModel convert(
    String input, {
    TimestampZone zone = TimestampZone.local,
  }) => repository.convert(input, zone: zone);

  String format(TimestampModel model, String label) => [
    ...model.unix,
    ...model.dates,
  ].firstWhere((format) => format.label == label).value;

  int seconds(TimestampModel model) => int.parse(format(model, 'Segundos'));

  group('numbers', () {
    test('writes a timestamp in seconds every way', () {
      final model = convert('1700000000');

      expect(model.source, TimestampSource.seconds);
      expect(model.interpretation, 'Timestamp Unix em segundos');
      expect(model.readIn, isNull);
      expect(model.unix.map((format) => format.value), [
        '1700000000',
        '1700000000000',
        '1700000000000000',
      ]);
      expect(format(model, 'Horário local'), '14/11/2023 19:13:20');
      expect(model.dates.first.note, 'UTC-03:00');
      expect(format(model, 'UTC'), '14/11/2023 22:13:20');
      expect(
        format(model, 'Por extenso'),
        'terça-feira, 14 de novembro de 2023, às 19:13:20',
      );
      expect(format(model, 'Em relação a agora'), 'há 3 dias');
      expect(format(model, 'ISO 8601 (UTC)'), '2023-11-14T22:13:20.000Z');
      expect(
        format(model, 'ISO 8601 (local)'),
        '2023-11-14T19:13:20.000-03:00',
      );
      expect(format(model, 'SQL (UTC)'), '2023-11-14 22:13:20');
      expect(format(model, 'HTTP (RFC 7231)'), 'Tue, 14 Nov 2023 22:13:20 GMT');
      expect(
        format(model, 'Calendário'),
        'Terça-feira · dia 318 do ano · semana ISO 2023-W46',
      );
    });

    test('tells the unit apart by the number of digits', () {
      expect(convert('1700000000000').source, TimestampSource.milliseconds);
      expect(convert('1700000000000000').source, TimestampSource.microseconds);
      expect(
        convert('1700000000000000000').source,
        TimestampSource.nanoseconds,
      );
      for (final input in [
        '1700000000000',
        '1700000000000000',
        '1700000000000000000',
      ]) {
        expect(seconds(convert(input)), _epoch1700, reason: input);
      }
      expect(convert('86400').source, TimestampSource.seconds);
      expect(format(convert('0'), 'UTC'), '01/01/1970 00:00:00');
    });

    test('keeps the fraction of seconds and milliseconds', () {
      final model = convert('1700000000.5');

      expect(format(model, 'Milissegundos'), '1700000000500');
      expect(format(model, 'UTC'), '14/11/2023 22:13:20,500');
      expect(format(model, 'ISO 8601 (UTC)'), '2023-11-14T22:13:20.500Z');
      expect(format(model, 'SQL (UTC)'), '2023-11-14 22:13:20.500');
      expect(
        format(convert('1700000000123,456'), 'Microssegundos'),
        '1700000000123456',
      );
    });

    test('counts negative timestamps down from 1970, rounding down', () {
      final model = convert('-0.5');

      expect(format(model, 'Segundos'), '-1');
      expect(format(model, 'Milissegundos'), '-500');
      expect(format(model, 'UTC'), '31/12/1969 23:59:59,500');
    });

    test('ignores quotes and a trailing comma around the value', () {
      expect(seconds(convert(' "1700000000", ')), _epoch1700);
      expect(seconds(convert("'1700000000'")), _epoch1700);
    });

    test('rejects numbers longer than a timestamp in nanoseconds', () {
      expect(
        () => convert('12345678901234567890'),
        throwsA(
          const TimestampFormatException(
            'Número longo demais para um timestamp: tem 20 dígitos, e o mais '
            'longo, em nanossegundos, tem 19.',
          ),
        ),
      );
    });
  });

  group('dates', () {
    test('reads a date without an offset in the chosen zone', () {
      final local = convert('14/11/2023 19:13:20');
      expect(seconds(local), _epoch1700);
      expect(local.readIn, TimestampZone.local);
      expect(
        local.interpretation,
        'Data sem fuso horário, lida no horário local',
      );

      final utc = convert('14/11/2023 19:13:20', zone: TimestampZone.utc);
      expect(seconds(utc), _epoch1700 - 3 * 3600);
      expect(utc.readIn, TimestampZone.utc);
    });

    test('takes the offset written in the date over the chosen zone', () {
      for (final input in [
        '2023-11-14T22:13:20Z',
        '2023-11-14T19:13:20-03:00',
        '2023-11-14 19:13:20 -0300',
        '14/11/2023 22:13:20 UTC',
        'Tue, 14 Nov 2023 22:13:20 GMT',
        '14 Nov 2023 19:13:20 -0300',
        'Tue Nov 14 2023 19:13:20 GMT-0300 (Horário Padrão de Brasília)',
      ]) {
        final model = convert(input, zone: TimestampZone.utc);
        expect(seconds(model), _epoch1700, reason: input);
        expect(model.readIn, isNull, reason: input);
      }
      expect(convert('2023-11-14T22:13:20Z').interpretation, 'Data em UTC');
      expect(
        convert('2023-11-14T19:13:20-03:00').interpretation,
        'Data com fuso UTC-03:00',
      );
    });

    test('reads dates in Portuguese', () {
      for (final input in [
        '14/11/2023 19:13:20',
        '14/11/2023, às 19:13:20',
        '14/11/2023 19h13:20',
        'terça-feira, 14 de novembro de 2023, às 19:13:20',
        '14 de Novembro de 2023 19:13:20',
      ]) {
        expect(seconds(convert(input)), _epoch1700, reason: input);
      }
      expect(
        format(convert('1º de março de 2026'), 'UTC'),
        '01/03/2026 03:00:00',
      );
      expect(
        format(convert('1 de marco de 2026'), 'Horário local'),
        '01/03/2026 00:00:00',
      );
    });

    test('reads back every format it writes', () {
      final model = convert('1700000000.25');
      final instant = model.instant;

      for (final label in [
        'Horário local',
        'Por extenso',
        'ISO 8601 (UTC)',
        'ISO 8601 (local)',
        'Milissegundos',
        'Microssegundos',
      ]) {
        expect(convert(format(model, label)).instant, instant, reason: label);
      }
      for (final label in ['UTC', 'SQL (UTC)']) {
        expect(
          convert(format(model, label), zone: TimestampZone.utc).instant,
          instant,
          reason: label,
        );
      }
      expect(
        convert(format(model, 'HTTP (RFC 7231)')).instant,
        DateTime.utc(2023, 11, 14, 22, 13, 20),
      );
    });

    test('explains dates that do not exist', () {
      expect(
        () => convert('31/02/2026'),
        throwsA(
          const TimestampFormatException(
            'O dia 31 não existe em fevereiro de 2026, que tem 28 dias.',
          ),
        ),
      );
      expect(
        () => convert('2026-13-01'),
        throwsA(
          const TimestampFormatException('O mês 13 não existe: use de 1 a 12.'),
        ),
      );
      expect(
        () => convert('27/11/2026 25:00'),
        throwsA(
          const TimestampFormatException('Hora 25 inválida: use de 0 a 23.'),
        ),
      );
      expect(
        () => convert('2026-11-27T10:00+19:00'),
        throwsA(isA<TimestampFormatException>()),
      );
    });

    test('says what it accepts when it recognizes nothing', () {
      expect(
        () => convert('amanhã'),
        throwsA(
          const TimestampFormatException(
            'Não reconheci “amanhã”. Digite um timestamp Unix (1700000000) ou '
            'uma data, como 27/11/2026 10:30 ou 2026-11-27T13:30:00Z.',
          ),
        ),
      );
    });
  });

  group('now', () {
    test('cuts the current time to the second', () {
      final now = TimestampRepository(
        clock: () => DateTime.utc(2026, 11, 27, 13, 30, 0, 999),
        localZone: const LocalZone.fixed(Duration(hours: -3)),
      ).now();

      expect(
        now.seconds,
        DateTime.utc(2026, 11, 27, 13, 30).millisecondsSinceEpoch ~/ 1000,
      );
      expect(now.local, '27/11/2026 10:30:00');
    });

    test('writes a picked date the way the text field reads it', () {
      expect(
        repository.inputFor(DateTime(2026, 11, 27, 10, 30)),
        '27/11/2026 10:30:00',
      );
    });
  });

  group('formats', () {
    final now = DateTime.utc(2026, 11, 27, 12);

    test('describe the time relative to now, in the largest unit', () {
      String relative(Duration offset) => formatRelative(now.add(offset), now);

      expect(relative(Duration.zero), 'agora');
      expect(relative(const Duration(seconds: -1)), 'há 1 segundo');
      expect(relative(const Duration(minutes: 5)), 'daqui a 5 minutos');
      expect(relative(const Duration(hours: -2, minutes: -59)), 'há 2 horas');
      expect(relative(const Duration(days: 1)), 'daqui a 1 dia');
      expect(relative(const Duration(days: -45)), 'há 1 mês');
      expect(relative(const Duration(days: 400)), 'daqui a 1 ano');
      expect(relative(const Duration(days: -3650)), 'há 9 anos');
    });

    test('give the exact difference past a minute', () {
      expect(
        formatExactDifference(now.add(const Duration(seconds: 59)), now),
        isNull,
      );
      expect(
        formatExactDifference(
          now.subtract(
            const Duration(days: 3, hours: 4, minutes: 12, seconds: 5),
          ),
          now,
        ),
        'diferença exata: 3 d 4 h 12 min 5 s',
      );
    });

    test('number ISO weeks across the turn of the year', () {
      expect(isoWeek(DateTime.utc(2026, 12, 31)), (2026, 53));
      expect(isoWeek(DateTime.utc(2027, 1, 3)), (2026, 53));
      expect(isoWeek(DateTime.utc(2027, 1, 4)), (2027, 1));
      expect(isoWeek(DateTime.utc(2024, 12, 30)), (2025, 1));
      expect(isoWeek(DateTime.utc(2023, 1, 1)), (2022, 52));
    });

    test('name the local zone only when the system gives a real name', () {
      expect(formatZone(const Duration(hours: -3), '-03'), 'UTC-03:00');
      expect(formatZone(const Duration(hours: -3), 'BRT'), 'UTC-03:00 (BRT)');
      expect(
        formatZone(const Duration(hours: 5, minutes: 30), 'IST'),
        'UTC+05:30 (IST)',
      );
      expect(formatZone(Duration.zero, 'UTC'), 'UTC+00:00');
    });
  });
}

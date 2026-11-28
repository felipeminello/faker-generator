import 'package:bloc_test/bloc_test.dart';
import 'package:fake_generator/timestamp/bloc/timestamp_bloc.dart';
import 'package:fake_generator/timestamp/data/local_zone.dart';
import 'package:fake_generator/timestamp/data/timestamp_model.dart';
import 'package:fake_generator/timestamp/data/timestamp_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('TimestampBloc', () {
    late DateTime now;
    late TimestampRepository repository;

    setUp(() {
      now = DateTime.utc(2023, 11, 14, 22, 13, 20);
      repository = TimestampRepository(
        clock: () => now,
        localZone: const LocalZone.fixed(Duration(hours: -3)),
      );
    });

    TimestampBloc build() =>
        TimestampBloc(repository, tick: const Duration(milliseconds: 10));

    test('starts empty, with no clock', () {
      final bloc = build();

      expect(bloc.state, const TimestampState());
      expect(bloc.state.hasInput, isFalse);
      bloc.close();
    });

    blocTest<TimestampBloc, TimestampState>(
      'converts the text as it is typed',
      build: build,
      act: (bloc) => bloc.add(const TimestampInputChanged('1700000000000')),
      verify: (bloc) {
        final timestamp = bloc.state.timestamp!;
        expect(timestamp.source, TimestampSource.milliseconds);
        expect(timestamp.unix.first.value, '1700000000');
        expect(bloc.state.error, isNull);
        expect(bloc.state.hasInput, isTrue);
      },
    );

    blocTest<TimestampBloc, TimestampState>(
      'says why it does not recognize the text',
      build: build,
      act: (bloc) => bloc.add(const TimestampInputChanged('31/02/2026')),
      verify: (bloc) {
        expect(bloc.state.timestamp, isNull);
        expect(bloc.state.error?.message, startsWith('O dia 31 não existe'));
      },
    );

    blocTest<TimestampBloc, TimestampState>(
      'rereads a date without an offset in the chosen zone, and keeps the '
      'choice for the next one',
      build: build,
      act: (bloc) => bloc
        ..add(const TimestampInputChanged('14/11/2023 19:13:20'))
        ..add(const TimestampZoneChanged(TimestampZone.utc))
        ..add(const TimestampInputChanged('14/11/2023 22:13:20')),
      verify: (bloc) {
        expect(bloc.state.zone, TimestampZone.utc);
        expect(bloc.state.timestamp?.readIn, TimestampZone.utc);
        expect(bloc.state.timestamp?.unix.first.value, '1700000000');
      },
    );

    blocTest<TimestampBloc, TimestampState>(
      '"Agora" converts the current time in seconds',
      build: build,
      act: (bloc) => bloc.add(const TimestampNowRequested()),
      verify: (bloc) {
        expect(bloc.state.input, '1700000000');
        expect(bloc.state.timestamp?.dates[3].value, 'agora');
      },
    );

    blocTest<TimestampBloc, TimestampState>(
      'reads a picked date on the local clock',
      build: build,
      seed: () => const TimestampState(zone: TimestampZone.utc),
      act: (bloc) =>
          bloc.add(TimestampDatePicked(DateTime(2023, 11, 14, 19, 13))),
      verify: (bloc) {
        expect(bloc.state.input, '14/11/2023 19:13:00');
        expect(bloc.state.zone, TimestampZone.local);
        expect(bloc.state.timestamp?.unix.first.value, '1699999980');
      },
    );

    blocTest<TimestampBloc, TimestampState>(
      'clears the text but keeps the zone',
      build: build,
      seed: () => const TimestampState(zone: TimestampZone.utc),
      act: (bloc) => bloc
        ..add(const TimestampInputChanged('1700000000'))
        ..add(const TimestampCleared()),
      verify: (bloc) {
        expect(bloc.state.hasInput, isFalse);
        expect(bloc.state.timestamp, isNull);
        expect(bloc.state.zone, TimestampZone.utc);
      },
    );

    blocTest<TimestampBloc, TimestampState>(
      'ticks while the clock runs, and only when the second changes',
      build: build,
      act: (bloc) async {
        bloc
          ..add(const TimestampInputChanged('1700000000'))
          ..add(const TimestampClockStarted());
        await Future<void>.delayed(const Duration(milliseconds: 50));
        now = now.add(const Duration(seconds: 5));
        await Future<void>.delayed(const Duration(milliseconds: 50));
        bloc.add(const TimestampClockStopped());
        await Future<void>.delayed(const Duration(milliseconds: 10));
        now = now.add(const Duration(seconds: 5));
        await Future<void>.delayed(const Duration(milliseconds: 50));
      },
      verify: (bloc) {
        expect(bloc.state.now?.seconds, 1700000005);
        expect(bloc.state.timestamp?.dates[3].value, 'há 5 segundos');
      },
    );
  });
}

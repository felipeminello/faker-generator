import 'package:bloc_test/bloc_test.dart';
import 'package:fake_generator/cpf/data/uf.dart';
import 'package:fake_generator/license_plate/bloc/license_plate_bloc.dart';
import 'package:fake_generator/license_plate/data/license_plate_model.dart';
import 'package:fake_generator/license_plate/data/license_plate_repository.dart';
import 'package:fake_generator/license_plate/data/plate_format.dart';
import 'package:fake_generator/shared/data/export_format.dart';
import 'package:fake_generator/shared/data/list_export_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../shared/fake_save_dialog.dart';

const _first = LicensePlateModel('BRA', 2019);
const _second = LicensePlateModel('ABC', 1234);
const _rio = LicensePlateModel('RIO', 42);

/// Hands out [_first], [_second], [_first]... for any state, [_rio] for Rio
/// de Janeiro, and records each request.
class _FakeLicensePlateRepository implements LicensePlateRepository {
  final requests = <(int, Uf?)>[];

  @override
  LicensePlateModel generate({Uf? uf}) => _first;

  @override
  List<LicensePlateModel> generateMany(int count, {Uf? uf}) {
    requests.add((count, uf));
    return [
      for (var i = 0; i < count; i++)
        uf == Uf.rj
            ? _rio
            : i.isEven
            ? _first
            : _second,
    ];
  }
}

void main() {
  late _FakeLicensePlateRepository repository;
  late FakeSaveDialog dialog;

  setUp(() {
    repository = _FakeLicensePlateRepository();
    dialog = FakeSaveDialog(Uri.file('/tmp/placas-mercosul.csv'));
  });

  LicensePlateBloc build() =>
      LicensePlateBloc(repository, ListExportRepository(saveFile: dialog.call));

  group('LicensePlateBloc', () {
    test('starts empty, one Mercosul plate of any state at a time', () {
      final state = build().state;
      expect(state, const LicensePlateState());
      expect(state.format, PlateFormat.mercosul);
      expect(state.uf, isNull);
      expect(state.values, isEmpty);
    });

    blocTest<LicensePlateBloc, LicensePlateState>(
      'generates as many plates as the amount asks for',
      build: build,
      act: (bloc) => bloc
        ..add(const LicensePlateCountChanged(3))
        ..add(const LicensePlateRequested()),
      expect: () => const [
        LicensePlateState(count: 3),
        LicensePlateState(count: 3, plates: [_first, _second, _first]),
      ],
      verify: (bloc) {
        expect(repository.requests, [(3, null)]);
        expect(bloc.state.values, ['BRA2A19', 'ABC1C34', 'BRA2A19']);
      },
    );

    blocTest<LicensePlateBloc, LicensePlateState>(
      'regenerates the plates on screen when the amount or the state changes',
      build: build,
      act: (bloc) => bloc
        ..add(const LicensePlateRequested())
        ..add(const LicensePlateCountChanged(2))
        ..add(const LicensePlateUfChanged(Uf.rj))
        ..add(const LicensePlateUfChanged(Uf.rj))
        ..add(const LicensePlateUfChanged(null)),
      expect: () => const [
        LicensePlateState(plates: [_first]),
        LicensePlateState(count: 2, plates: [_first, _second]),
        LicensePlateState(count: 2, uf: Uf.rj, plates: [_rio, _rio]),
        LicensePlateState(count: 2, plates: [_first, _second]),
      ],
      verify: (_) => expect(repository.requests, [
        (1, null),
        (2, null),
        (2, Uf.rj),
        (2, null),
      ]),
    );

    blocTest<LicensePlateBloc, LicensePlateState>(
      'changing the state with nothing on screen only changes the option',
      build: build,
      act: (bloc) => bloc.add(const LicensePlateUfChanged(Uf.sp)),
      expect: () => const [LicensePlateState(uf: Uf.sp)],
      verify: (_) => expect(repository.requests, isEmpty),
    );

    blocTest<LicensePlateBloc, LicensePlateState>(
      'clamps the amount to 1..maxCount',
      build: build,
      act: (bloc) => bloc
        ..add(const LicensePlateCountChanged(5000))
        ..add(const LicensePlateCountChanged(0)),
      expect: () => const [
        LicensePlateState(count: LicensePlateRepository.maxCount),
        LicensePlateState(count: 1),
      ],
    );

    blocTest<LicensePlateBloc, LicensePlateState>(
      'the format and the hyphen convert the plates on screen without '
      'regenerating them',
      build: build,
      act: (bloc) => bloc
        ..add(const LicensePlateCountChanged(2))
        ..add(const LicensePlateRequested())
        ..add(const LicensePlateFormatChanged(PlateFormat.old)),
      verify: (bloc) {
        expect(bloc.state.values, ['BRA-2019', 'ABC-1234']);
        expect(bloc.state.plates, [_first, _second]);
        expect(repository.requests, hasLength(1));
      },
    );

    blocTest<LicensePlateBloc, LicensePlateState>(
      'an old plate without hyphen',
      build: build,
      seed: () =>
          const LicensePlateState(format: PlateFormat.old, plates: [_second]),
      act: (bloc) => bloc.add(const LicensePlateHyphenToggled(false)),
      verify: (bloc) => expect(bloc.state.values, ['ABC1234']),
    );

    blocTest<LicensePlateBloc, LicensePlateState>(
      'the hyphen never shows on Mercosul plates',
      build: build,
      seed: () => const LicensePlateState(plates: [_second]),
      act: (bloc) => bloc.add(const LicensePlateHyphenToggled(true)),
      verify: (bloc) => expect(bloc.state.values, ['ABC1C34']),
    );

    blocTest<LicensePlateBloc, LicensePlateState>(
      'clearing keeps the options',
      build: build,
      seed: () => const LicensePlateState(
        count: 2,
        uf: Uf.rj,
        format: PlateFormat.old,
        plates: [_rio, _rio],
      ),
      act: (bloc) => bloc.add(const LicensePlateCleared()),
      expect: () => const [
        LicensePlateState(count: 2, uf: Uf.rj, format: PlateFormat.old),
      ],
    );

    blocTest<LicensePlateBloc, LicensePlateState>(
      'exports the plates on screen, as shown, named after the format',
      build: build,
      seed: () => const LicensePlateState(count: 2, plates: [_first, _second]),
      act: (bloc) =>
          bloc.add(const LicensePlateExportRequested(ExportFormat.csv)),
      expect: () => [
        const LicensePlateState(
          count: 2,
          plates: [_first, _second],
          export: ExportStatus.saving,
        ),
        LicensePlateState(
          count: 2,
          plates: const [_first, _second],
          export: ExportStatus.saved,
          savedTo: Uri.file('/tmp/placas-mercosul.csv'),
        ),
      ],
      verify: (_) {
        expect(dialog.saved.single.fileName, 'placas-mercosul.csv');
        expect(dialog.saved.single.mimeType, 'text/csv');
        expect(dialog.saved.single.text, 'placa\nBRA2A19\nABC1C34\n');
      },
    );

    blocTest<LicensePlateBloc, LicensePlateState>(
      'names the file after the state too',
      build: build,
      seed: () => const LicensePlateState(
        uf: Uf.rj,
        format: PlateFormat.old,
        plates: [_rio],
      ),
      act: (bloc) =>
          bloc.add(const LicensePlateExportRequested(ExportFormat.txt)),
      verify: (_) {
        expect(dialog.saved.single.fileName, 'placas-antigas-rj.txt');
        expect(dialog.saved.single.text, 'RIO-0042\n');
      },
    );

    blocTest<LicensePlateBloc, LicensePlateState>(
      'reports a cancelled export',
      build: () {
        dialog = FakeSaveDialog();
        return build();
      },
      seed: () => const LicensePlateState(plates: [_first]),
      act: (bloc) =>
          bloc.add(const LicensePlateExportRequested(ExportFormat.txt)),
      expect: () => const [
        LicensePlateState(plates: [_first], export: ExportStatus.saving),
        LicensePlateState(plates: [_first], export: ExportStatus.cancelled),
      ],
    );

    blocTest<LicensePlateBloc, LicensePlateState>(
      'reports a failed export',
      build: () {
        dialog = FakeSaveDialog(Exception('disk full'));
        return build();
      },
      seed: () => const LicensePlateState(plates: [_first]),
      act: (bloc) =>
          bloc.add(const LicensePlateExportRequested(ExportFormat.json)),
      expect: () => const [
        LicensePlateState(plates: [_first], export: ExportStatus.saving),
        LicensePlateState(plates: [_first], export: ExportStatus.failed),
      ],
    );

    blocTest<LicensePlateBloc, LicensePlateState>(
      'has nothing to export before generating',
      build: build,
      act: (bloc) =>
          bloc.add(const LicensePlateExportRequested(ExportFormat.csv)),
      expect: () => const <LicensePlateState>[],
      verify: (_) => expect(dialog.saved, isEmpty),
    );
  });
}

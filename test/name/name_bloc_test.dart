import 'package:bloc_test/bloc_test.dart';
import 'package:fake_generator/name/bloc/name_bloc.dart';
import 'package:fake_generator/name/data/name_gender.dart';
import 'package:fake_generator/name/data/name_model.dart';
import 'package:fake_generator/name/data/name_repository.dart';
import 'package:fake_generator/shared/data/export_format.dart';
import 'package:fake_generator/shared/data/list_export_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../shared/fake_save_dialog.dart';

const _joao = NameModel(
  gender: NameGender.male,
  firstName: 'João Pedro',
  surnames: ['Oliveira', 'dos Santos'],
);
const _carlos = NameModel(
  gender: NameGender.male,
  firstName: 'Carlos',
  surnames: ['Souza'],
  suffix: 'Júnior',
);
const _maria = NameModel(
  gender: NameGender.female,
  firstName: 'Maria Eduarda',
  surnames: ['Costa', 'de Jesus'],
);

/// Hands out [_joao], [_carlos], [_joao]... for men, [_maria] for women,
/// and records each request.
class _FakeNameRepository implements NameRepository {
  final requests = <(int, NameGender)>[];

  @override
  NameModel generate(NameGender gender) => _joao;

  @override
  List<NameModel> generateMany(int count, NameGender gender) {
    requests.add((count, gender));
    return [
      for (var i = 0; i < count; i++)
        gender == NameGender.female
            ? _maria
            : i.isEven
            ? _joao
            : _carlos,
    ];
  }
}

void main() {
  late _FakeNameRepository repository;
  late FakeSaveDialog dialog;

  setUp(() {
    repository = _FakeNameRepository();
    dialog = FakeSaveDialog(Uri.file('/tmp/nomes-masculinos.csv'));
  });

  NameBloc build() =>
      NameBloc(repository, ListExportRepository(saveFile: dialog.call));

  group('NameBloc', () {
    test('starts empty, one male name at a time', () {
      final state = build().state;
      expect(state, const NameState());
      expect(state.count, 1);
      expect(state.gender, NameGender.male);
      expect(state.values, isEmpty);
    });

    blocTest<NameBloc, NameState>(
      'generates as many names as the amount asks for',
      build: build,
      act: (bloc) => bloc
        ..add(const NameCountChanged(3))
        ..add(const NameRequested()),
      expect: () => const [
        NameState(count: 3),
        NameState(count: 3, names: [_joao, _carlos, _joao]),
      ],
      verify: (bloc) {
        expect(repository.requests, [(3, NameGender.male)]);
        expect(bloc.state.values, [
          'João Pedro Oliveira dos Santos',
          'Carlos Souza Júnior',
          'João Pedro Oliveira dos Santos',
        ]);
      },
    );

    blocTest<NameBloc, NameState>(
      'regenerates the names on screen when the amount or the gender changes',
      build: build,
      act: (bloc) => bloc
        ..add(const NameRequested())
        ..add(const NameCountChanged(2))
        ..add(const NameGenderChanged(NameGender.female))
        ..add(const NameGenderChanged(NameGender.female))
        ..add(const NameGenderChanged(NameGender.male)),
      expect: () => const [
        NameState(names: [_joao]),
        NameState(count: 2, names: [_joao, _carlos]),
        NameState(count: 2, gender: NameGender.female, names: [_maria, _maria]),
        NameState(count: 2, names: [_joao, _carlos]),
      ],
      verify: (_) => expect(repository.requests, [
        (1, NameGender.male),
        (2, NameGender.male),
        (2, NameGender.female),
        (2, NameGender.male),
      ]),
    );

    blocTest<NameBloc, NameState>(
      'changing the gender with nothing on screen only changes the option',
      build: build,
      act: (bloc) => bloc.add(const NameGenderChanged(NameGender.female)),
      expect: () => const [NameState(gender: NameGender.female)],
      verify: (_) => expect(repository.requests, isEmpty),
    );

    blocTest<NameBloc, NameState>(
      'clamps the amount to 1..maxCount',
      build: build,
      act: (bloc) => bloc
        ..add(const NameCountChanged(5000))
        ..add(const NameCountChanged(0)),
      expect: () => const [
        NameState(count: NameRepository.maxCount),
        NameState(count: 1),
      ],
    );

    blocTest<NameBloc, NameState>(
      'clearing keeps the options',
      build: build,
      seed: () => const NameState(
        count: 2,
        gender: NameGender.female,
        names: [_maria, _maria],
      ),
      act: (bloc) => bloc.add(const NameCleared()),
      expect: () => const [NameState(count: 2, gender: NameGender.female)],
    );

    blocTest<NameBloc, NameState>(
      'exports the names on screen, named after the gender',
      build: build,
      seed: () => const NameState(count: 2, names: [_joao, _carlos]),
      act: (bloc) => bloc.add(const NameExportRequested(ExportFormat.csv)),
      expect: () => [
        const NameState(
          count: 2,
          names: [_joao, _carlos],
          export: ExportStatus.saving,
        ),
        NameState(
          count: 2,
          names: const [_joao, _carlos],
          export: ExportStatus.saved,
          savedTo: Uri.file('/tmp/nomes-masculinos.csv'),
        ),
      ],
      verify: (_) {
        expect(dialog.saved.single.fileName, 'nomes-masculinos.csv');
        expect(dialog.saved.single.mimeType, 'text/csv');
        expect(
          dialog.saved.single.text,
          'nome\nJoão Pedro Oliveira dos Santos\nCarlos Souza Júnior\n',
        );
      },
    );

    blocTest<NameBloc, NameState>(
      'names a list of women after them',
      build: build,
      seed: () => const NameState(gender: NameGender.female, names: [_maria]),
      act: (bloc) => bloc.add(const NameExportRequested(ExportFormat.txt)),
      verify: (_) {
        expect(dialog.saved.single.fileName, 'nomes-femininos.txt');
        expect(dialog.saved.single.text, 'Maria Eduarda Costa de Jesus\n');
      },
    );

    blocTest<NameBloc, NameState>(
      'reports a cancelled export',
      build: () {
        dialog = FakeSaveDialog();
        return build();
      },
      seed: () => const NameState(names: [_joao]),
      act: (bloc) => bloc.add(const NameExportRequested(ExportFormat.txt)),
      expect: () => const [
        NameState(names: [_joao], export: ExportStatus.saving),
        NameState(names: [_joao], export: ExportStatus.cancelled),
      ],
    );

    blocTest<NameBloc, NameState>(
      'reports a failed export',
      build: () {
        dialog = FakeSaveDialog(Exception('disk full'));
        return build();
      },
      seed: () => const NameState(names: [_joao]),
      act: (bloc) => bloc.add(const NameExportRequested(ExportFormat.json)),
      expect: () => const [
        NameState(names: [_joao], export: ExportStatus.saving),
        NameState(names: [_joao], export: ExportStatus.failed),
      ],
    );

    blocTest<NameBloc, NameState>(
      'has nothing to export before generating',
      build: build,
      act: (bloc) => bloc.add(const NameExportRequested(ExportFormat.csv)),
      expect: () => const <NameState>[],
      verify: (_) => expect(dialog.saved, isEmpty),
    );
  });
}

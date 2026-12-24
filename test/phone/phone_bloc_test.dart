import 'package:bloc_test/bloc_test.dart';
import 'package:fake_generator/cpf/data/uf.dart';
import 'package:fake_generator/phone/bloc/phone_bloc.dart';
import 'package:fake_generator/phone/data/phone_format.dart';
import 'package:fake_generator/phone/data/phone_kind.dart';
import 'package:fake_generator/phone/data/phone_model.dart';
import 'package:fake_generator/phone/data/phone_repository.dart';
import 'package:fake_generator/shared/data/export_format.dart';
import 'package:fake_generator/shared/data/list_export_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../shared/fake_save_dialog.dart';

const _first = PhoneModel(11, '987654321');
const _second = PhoneModel(85, '991234567');
const _landline = PhoneModel(21, '31234567');

/// Hands out [_first], [_second], [_first]... for mobile numbers,
/// [_landline] for landlines, and records each request.
class _FakePhoneRepository implements PhoneRepository {
  final requests = <(int, PhoneKind, Uf?)>[];

  @override
  PhoneModel generate(PhoneKind kind, {Uf? uf}) => _first;

  @override
  List<PhoneModel> generateMany(int count, PhoneKind kind, {Uf? uf}) {
    requests.add((count, kind, uf));
    return [
      for (var i = 0; i < count; i++)
        kind == PhoneKind.landline
            ? _landline
            : i.isEven
            ? _first
            : _second,
    ];
  }
}

void main() {
  late _FakePhoneRepository repository;
  late FakeSaveDialog dialog;

  setUp(() {
    repository = _FakePhoneRepository();
    dialog = FakeSaveDialog(Uri.file('/tmp/telefones-celulares.csv'));
  });

  PhoneBloc build() =>
      PhoneBloc(repository, ListExportRepository(saveFile: dialog.call));

  group('PhoneBloc', () {
    test('starts empty, one mobile number of any state at a time', () {
      final state = build().state;
      expect(state, const PhoneState());
      expect(state.kind, PhoneKind.mobile);
      expect(state.uf, isNull);
      expect(state.format, PhoneFormat.national);
      expect(state.values, isEmpty);
    });

    blocTest<PhoneBloc, PhoneState>(
      'generates as many numbers as the amount asks for',
      build: build,
      act: (bloc) => bloc
        ..add(const PhoneCountChanged(3))
        ..add(const PhoneRequested()),
      expect: () => const [
        PhoneState(count: 3),
        PhoneState(count: 3, phones: [_first, _second, _first]),
      ],
      verify: (bloc) {
        expect(repository.requests, [(3, PhoneKind.mobile, null)]);
        expect(bloc.state.values, [
          '(11) 98765-4321',
          '(85) 99123-4567',
          '(11) 98765-4321',
        ]);
      },
    );

    blocTest<PhoneBloc, PhoneState>(
      'regenerates the numbers on screen when the amount, the kind or the '
      'state changes',
      build: build,
      act: (bloc) => bloc
        ..add(const PhoneRequested())
        ..add(const PhoneCountChanged(2))
        ..add(const PhoneKindChanged(PhoneKind.landline))
        ..add(const PhoneKindChanged(PhoneKind.landline))
        ..add(const PhoneUfChanged(Uf.rj))
        ..add(const PhoneUfChanged(Uf.rj))
        ..add(const PhoneUfChanged(null)),
      expect: () => const [
        PhoneState(phones: [_first]),
        PhoneState(count: 2, phones: [_first, _second]),
        PhoneState(
          count: 2,
          kind: PhoneKind.landline,
          phones: [_landline, _landline],
        ),
        PhoneState(
          count: 2,
          kind: PhoneKind.landline,
          uf: Uf.rj,
          phones: [_landline, _landline],
        ),
        PhoneState(
          count: 2,
          kind: PhoneKind.landline,
          phones: [_landline, _landline],
        ),
      ],
      verify: (_) => expect(repository.requests, [
        (1, PhoneKind.mobile, null),
        (2, PhoneKind.mobile, null),
        (2, PhoneKind.landline, null),
        (2, PhoneKind.landline, Uf.rj),
        (2, PhoneKind.landline, null),
      ]),
    );

    blocTest<PhoneBloc, PhoneState>(
      'changing the options with nothing on screen generates nothing',
      build: build,
      act: (bloc) => bloc
        ..add(const PhoneKindChanged(PhoneKind.landline))
        ..add(const PhoneUfChanged(Uf.sp)),
      expect: () => const [
        PhoneState(kind: PhoneKind.landline),
        PhoneState(kind: PhoneKind.landline, uf: Uf.sp),
      ],
      verify: (_) => expect(repository.requests, isEmpty),
    );

    blocTest<PhoneBloc, PhoneState>(
      'clamps the amount to 1..maxCount',
      build: build,
      act: (bloc) => bloc
        ..add(const PhoneCountChanged(5000))
        ..add(const PhoneCountChanged(0)),
      expect: () => const [
        PhoneState(count: PhoneRepository.maxCount),
        PhoneState(count: 1),
      ],
    );

    blocTest<PhoneBloc, PhoneState>(
      'the format rewrites the numbers on screen without regenerating them',
      build: build,
      act: (bloc) => bloc
        ..add(const PhoneCountChanged(2))
        ..add(const PhoneRequested())
        ..add(const PhoneFormatChanged(PhoneFormat.e164)),
      verify: (bloc) {
        expect(bloc.state.values, ['+5511987654321', '+5585991234567']);
        expect(bloc.state.phones, [_first, _second]);
        expect(repository.requests, hasLength(1));
      },
    );

    blocTest<PhoneBloc, PhoneState>(
      'clearing keeps the options',
      build: build,
      seed: () => const PhoneState(
        count: 2,
        kind: PhoneKind.landline,
        uf: Uf.rj,
        format: PhoneFormat.digits,
        phones: [_landline, _landline],
      ),
      act: (bloc) => bloc.add(const PhoneCleared()),
      expect: () => const [
        PhoneState(
          count: 2,
          kind: PhoneKind.landline,
          uf: Uf.rj,
          format: PhoneFormat.digits,
        ),
      ],
    );

    blocTest<PhoneBloc, PhoneState>(
      'exports the numbers on screen, as shown, named after the kind',
      build: build,
      seed: () => const PhoneState(count: 2, phones: [_first, _second]),
      act: (bloc) => bloc.add(const PhoneExportRequested(ExportFormat.csv)),
      expect: () => [
        const PhoneState(
          count: 2,
          phones: [_first, _second],
          export: ExportStatus.saving,
        ),
        PhoneState(
          count: 2,
          phones: const [_first, _second],
          export: ExportStatus.saved,
          savedTo: Uri.file('/tmp/telefones-celulares.csv'),
        ),
      ],
      verify: (_) {
        expect(dialog.saved.single.fileName, 'telefones-celulares.csv');
        expect(dialog.saved.single.mimeType, 'text/csv');
        expect(
          dialog.saved.single.text,
          'telefone\n(11) 98765-4321\n(85) 99123-4567\n',
        );
      },
    );

    blocTest<PhoneBloc, PhoneState>(
      'names the file after the state too',
      build: build,
      seed: () => const PhoneState(
        kind: PhoneKind.landline,
        uf: Uf.rj,
        format: PhoneFormat.digits,
        phones: [_landline],
      ),
      act: (bloc) => bloc.add(const PhoneExportRequested(ExportFormat.txt)),
      verify: (_) {
        expect(dialog.saved.single.fileName, 'telefones-fixos-rj.txt');
        expect(dialog.saved.single.text, '2131234567\n');
      },
    );

    blocTest<PhoneBloc, PhoneState>(
      'reports a cancelled export',
      build: () {
        dialog = FakeSaveDialog();
        return build();
      },
      seed: () => const PhoneState(phones: [_first]),
      act: (bloc) => bloc.add(const PhoneExportRequested(ExportFormat.txt)),
      expect: () => const [
        PhoneState(phones: [_first], export: ExportStatus.saving),
        PhoneState(phones: [_first], export: ExportStatus.cancelled),
      ],
    );

    blocTest<PhoneBloc, PhoneState>(
      'reports a failed export',
      build: () {
        dialog = FakeSaveDialog(Exception('disk full'));
        return build();
      },
      seed: () => const PhoneState(phones: [_first]),
      act: (bloc) => bloc.add(const PhoneExportRequested(ExportFormat.json)),
      expect: () => const [
        PhoneState(phones: [_first], export: ExportStatus.saving),
        PhoneState(phones: [_first], export: ExportStatus.failed),
      ],
    );

    blocTest<PhoneBloc, PhoneState>(
      'has nothing to export before generating',
      build: build,
      act: (bloc) => bloc.add(const PhoneExportRequested(ExportFormat.csv)),
      expect: () => const <PhoneState>[],
      verify: (_) => expect(dialog.saved, isEmpty),
    );
  });
}

import 'package:bloc_test/bloc_test.dart';
import 'package:fake_generator/credit_card/bloc/credit_card_bloc.dart';
import 'package:fake_generator/credit_card/data/card_brand.dart';
import 'package:fake_generator/credit_card/data/credit_card_model.dart';
import 'package:fake_generator/credit_card/data/credit_card_repository.dart';
import 'package:fake_generator/shared/data/export_format.dart';
import 'package:fake_generator/shared/data/list_export_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../shared/fake_save_dialog.dart';

const _first = CreditCardModel(CardBrand.visa, '4111111111111111');
const _second = CreditCardModel(CardBrand.visa, '4012888888881881');
const _amex = CreditCardModel(CardBrand.amex, '378282246310005');

/// Hands out [_first], [_second], [_first]... for Visa, [_amex] for anything
/// else, and records each request.
class _FakeCreditCardRepository implements CreditCardRepository {
  final requests = <(int, CardBrand)>[];

  @override
  CreditCardModel generate(CardBrand brand) => _first;

  @override
  List<CreditCardModel> generateMany(int count, CardBrand brand) {
    requests.add((count, brand));
    return [
      for (var i = 0; i < count; i++)
        brand != CardBrand.visa
            ? _amex
            : i.isEven
            ? _first
            : _second,
    ];
  }
}

void main() {
  late _FakeCreditCardRepository repository;
  late FakeSaveDialog dialog;

  setUp(() {
    repository = _FakeCreditCardRepository();
    dialog = FakeSaveDialog(Uri.file('/tmp/cartoes-visa.csv'));
  });

  CreditCardBloc build() =>
      CreditCardBloc(repository, ListExportRepository(saveFile: dialog.call));

  group('CreditCardBloc', () {
    test('starts empty, one spaced Visa number at a time', () {
      expect(build().state, const CreditCardState());
      expect(build().state.brand, CardBrand.visa);
      expect(build().state.values, isEmpty);
    });

    blocTest<CreditCardBloc, CreditCardState>(
      'generates as many numbers as the amount asks for',
      build: build,
      act: (bloc) => bloc
        ..add(const CreditCardCountChanged(3))
        ..add(const CreditCardRequested()),
      expect: () => const [
        CreditCardState(count: 3),
        CreditCardState(count: 3, cards: [_first, _second, _first]),
      ],
      verify: (_) => expect(repository.requests, [(3, CardBrand.visa)]),
    );

    blocTest<CreditCardBloc, CreditCardState>(
      'regenerates the numbers on screen when the amount or the brand changes',
      build: build,
      act: (bloc) => bloc
        ..add(const CreditCardRequested())
        ..add(const CreditCardCountChanged(2))
        ..add(const CreditCardBrandChanged(CardBrand.amex))
        ..add(const CreditCardBrandChanged(CardBrand.amex)),
      expect: () => const [
        CreditCardState(cards: [_first]),
        CreditCardState(count: 2, cards: [_first, _second]),
        CreditCardState(count: 2, brand: CardBrand.amex, cards: [_amex, _amex]),
      ],
      verify: (_) => expect(repository.requests, [
        (1, CardBrand.visa),
        (2, CardBrand.visa),
        (2, CardBrand.amex),
      ]),
    );

    blocTest<CreditCardBloc, CreditCardState>(
      'changing the brand with nothing on screen only changes the option',
      build: build,
      act: (bloc) => bloc.add(const CreditCardBrandChanged(CardBrand.elo)),
      expect: () => const [CreditCardState(brand: CardBrand.elo)],
      verify: (_) => expect(repository.requests, isEmpty),
    );

    blocTest<CreditCardBloc, CreditCardState>(
      'clamps the amount to 1..maxCount',
      build: build,
      act: (bloc) => bloc
        ..add(const CreditCardCountChanged(5000))
        ..add(const CreditCardCountChanged(0)),
      expect: () => const [
        CreditCardState(count: CreditCardRepository.maxCount),
        CreditCardState(count: 1),
      ],
    );

    blocTest<CreditCardBloc, CreditCardState>(
      'the spacing only changes how the numbers are shown',
      build: build,
      act: (bloc) => bloc
        ..add(const CreditCardRequested())
        ..add(const CreditCardMaskToggled(false)),
      verify: (bloc) {
        expect(bloc.state.values, ['4111111111111111']);
        expect(repository.requests, hasLength(1));
      },
    );

    blocTest<CreditCardBloc, CreditCardState>(
      'clearing keeps the options',
      build: build,
      seed: () => const CreditCardState(
        count: 2,
        brand: CardBrand.amex,
        cards: [_amex, _amex],
      ),
      act: (bloc) => bloc.add(const CreditCardCleared()),
      expect: () => const [CreditCardState(count: 2, brand: CardBrand.amex)],
    );

    blocTest<CreditCardBloc, CreditCardState>(
      'exports the numbers on screen, as shown, named after the brand',
      build: build,
      seed: () => const CreditCardState(count: 2, cards: [_first, _second]),
      act: (bloc) =>
          bloc.add(const CreditCardExportRequested(ExportFormat.csv)),
      expect: () => [
        const CreditCardState(
          count: 2,
          cards: [_first, _second],
          export: ExportStatus.saving,
        ),
        CreditCardState(
          count: 2,
          cards: const [_first, _second],
          export: ExportStatus.saved,
          savedTo: Uri.file('/tmp/cartoes-visa.csv'),
        ),
      ],
      verify: (_) {
        expect(dialog.saved.single.fileName, 'cartoes-visa.csv');
        expect(dialog.saved.single.mimeType, 'text/csv');
        expect(
          dialog.saved.single.text,
          'cartao\n4111 1111 1111 1111\n4012 8888 8888 1881\n',
        );
      },
    );

    blocTest<CreditCardBloc, CreditCardState>(
      'reports a cancelled export',
      build: () {
        dialog = FakeSaveDialog();
        return build();
      },
      seed: () => const CreditCardState(cards: [_first]),
      act: (bloc) =>
          bloc.add(const CreditCardExportRequested(ExportFormat.txt)),
      expect: () => const [
        CreditCardState(cards: [_first], export: ExportStatus.saving),
        CreditCardState(cards: [_first], export: ExportStatus.cancelled),
      ],
    );

    blocTest<CreditCardBloc, CreditCardState>(
      'reports a failed export',
      build: () {
        dialog = FakeSaveDialog(Exception('disk full'));
        return build();
      },
      seed: () => const CreditCardState(cards: [_first]),
      act: (bloc) =>
          bloc.add(const CreditCardExportRequested(ExportFormat.json)),
      expect: () => const [
        CreditCardState(cards: [_first], export: ExportStatus.saving),
        CreditCardState(cards: [_first], export: ExportStatus.failed),
      ],
    );

    blocTest<CreditCardBloc, CreditCardState>(
      'has nothing to export before generating',
      build: build,
      act: (bloc) =>
          bloc.add(const CreditCardExportRequested(ExportFormat.csv)),
      expect: () => const <CreditCardState>[],
      verify: (_) => expect(dialog.saved, isEmpty),
    );
  });
}

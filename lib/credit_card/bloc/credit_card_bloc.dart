import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../shared/data/export_format.dart';
import '../../shared/data/list_export_repository.dart';
import '../data/card_brand.dart';
import '../data/credit_card_model.dart';
import '../data/credit_card_repository.dart';

part 'credit_card_event.dart';
part 'credit_card_state.dart';

/// Mediates between the card number UI, the [CreditCardRepository]
/// (generation) and the [ListExportRepository] (saving the list as a file).
///
/// Like `CpfBloc`, it owns the options (amount, brand and spacing). Changing
/// the amount or the brand while numbers are on screen regenerates them; the
/// spacing only changes how they are shown.
class CreditCardBloc extends Bloc<CreditCardEvent, CreditCardState> {
  CreditCardBloc(this._repository, this._exports)
    : super(const CreditCardState()) {
    on<CreditCardCountChanged>(_onCountChanged);
    on<CreditCardBrandChanged>(_onBrandChanged);
    on<CreditCardMaskToggled>(_onMaskToggled);
    on<CreditCardRequested>(_onRequested);
    on<CreditCardCleared>(_onCleared);
    on<CreditCardExportRequested>(_onExportRequested);
  }

  final CreditCardRepository _repository;
  final ListExportRepository _exports;

  void _onCountChanged(
    CreditCardCountChanged event,
    Emitter<CreditCardState> emit,
  ) {
    final count = event.count.clamp(1, CreditCardRepository.maxCount);
    if (count == state.count) return;
    emit(_withOptions(state.copyWith(count: count)));
  }

  void _onBrandChanged(
    CreditCardBrandChanged event,
    Emitter<CreditCardState> emit,
  ) {
    if (event.brand == state.brand) return;
    emit(_withOptions(state.copyWith(brand: event.brand)));
  }

  void _onMaskToggled(
    CreditCardMaskToggled event,
    Emitter<CreditCardState> emit,
  ) {
    emit(state.copyWith(masked: event.masked));
  }

  void _onRequested(CreditCardRequested event, Emitter<CreditCardState> emit) {
    emit(state.copyWith(cards: _generate(state)));
  }

  void _onCleared(CreditCardCleared event, Emitter<CreditCardState> emit) {
    emit(state.copyWith(cards: const []));
  }

  /// Saves the list that is on screen when the user asks, even if it is
  /// regenerated while the dialog is open.
  Future<void> _onExportRequested(
    CreditCardExportRequested event,
    Emitter<CreditCardState> emit,
  ) async {
    if (!state.canExport) return;
    final values = state.values;

    emit(state.withExport(ExportStatus.saving));
    try {
      final savedTo = await _exports.save(
        fileName: 'cartoes-${state.brand.name}',
        column: 'cartao',
        values: values,
        format: event.format,
      );
      emit(
        savedTo == null
            ? state.withExport(ExportStatus.cancelled)
            : state.withExport(ExportStatus.saved, savedTo: savedTo),
      );
    } on Exception {
      emit(state.withExport(ExportStatus.failed));
    }
  }

  /// Regenerates the numbers for [next] when some are already on screen.
  CreditCardState _withOptions(CreditCardState next) =>
      next.hasValues ? next.copyWith(cards: _generate(next)) : next;

  List<CreditCardModel> _generate(CreditCardState from) =>
      _repository.generateMany(from.count, from.brand);
}

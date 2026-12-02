import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../cpf/data/uf.dart';
import '../../shared/data/export_format.dart';
import '../../shared/data/list_export_repository.dart';
import '../data/license_plate_model.dart';
import '../data/license_plate_repository.dart';
import '../data/plate_format.dart';

part 'license_plate_event.dart';
part 'license_plate_state.dart';

/// Mediates between the plate UI, the [LicensePlateRepository] (generation)
/// and the [ListExportRepository] (saving the list as a file).
///
/// Like `CpfBloc`, it owns the options (amount, unit of the federation,
/// format and hyphen). Changing the amount or the unit while plates are on
/// screen regenerates them; the format and the hyphen only change how they
/// are shown, so switching formats converts the plates on screen.
class LicensePlateBloc extends Bloc<LicensePlateEvent, LicensePlateState> {
  LicensePlateBloc(this._repository, this._exports)
    : super(const LicensePlateState()) {
    on<LicensePlateCountChanged>(_onCountChanged);
    on<LicensePlateUfChanged>(_onUfChanged);
    on<LicensePlateFormatChanged>(_onFormatChanged);
    on<LicensePlateHyphenToggled>(_onHyphenToggled);
    on<LicensePlateRequested>(_onRequested);
    on<LicensePlateCleared>(_onCleared);
    on<LicensePlateExportRequested>(_onExportRequested);
  }

  final LicensePlateRepository _repository;
  final ListExportRepository _exports;

  void _onCountChanged(
    LicensePlateCountChanged event,
    Emitter<LicensePlateState> emit,
  ) {
    final count = event.count.clamp(1, LicensePlateRepository.maxCount);
    if (count == state.count) return;
    emit(_withOptions(state.copyWith(count: count)));
  }

  void _onUfChanged(
    LicensePlateUfChanged event,
    Emitter<LicensePlateState> emit,
  ) {
    if (event.uf == state.uf) return;
    emit(_withOptions(state.copyWith(uf: event.uf, anyUf: event.uf == null)));
  }

  void _onFormatChanged(
    LicensePlateFormatChanged event,
    Emitter<LicensePlateState> emit,
  ) {
    emit(state.copyWith(format: event.format));
  }

  void _onHyphenToggled(
    LicensePlateHyphenToggled event,
    Emitter<LicensePlateState> emit,
  ) {
    emit(state.copyWith(hyphen: event.hyphen));
  }

  void _onRequested(
    LicensePlateRequested event,
    Emitter<LicensePlateState> emit,
  ) {
    emit(state.copyWith(plates: _generate(state)));
  }

  void _onCleared(LicensePlateCleared event, Emitter<LicensePlateState> emit) {
    emit(state.copyWith(plates: const []));
  }

  /// Saves the list that is on screen when the user asks, even if it is
  /// regenerated while the dialog is open.
  Future<void> _onExportRequested(
    LicensePlateExportRequested event,
    Emitter<LicensePlateState> emit,
  ) async {
    if (!state.canExport) return;
    final values = state.values;
    final uf = state.uf;

    emit(state.withExport(ExportStatus.saving));
    try {
      final savedTo = await _exports.save(
        fileName: [
          'placas',
          state.format.fileName,
          ?uf?.code.toLowerCase(),
        ].join('-'),
        column: 'placa',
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

  /// Regenerates the plates for [next] when some are already on screen.
  LicensePlateState _withOptions(LicensePlateState next) =>
      next.hasValues ? next.copyWith(plates: _generate(next)) : next;

  List<LicensePlateModel> _generate(LicensePlateState from) =>
      _repository.generateMany(from.count, uf: from.uf);
}

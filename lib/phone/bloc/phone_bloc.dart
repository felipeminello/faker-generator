import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../cpf/data/uf.dart';
import '../../shared/data/export_format.dart';
import '../../shared/data/list_export_repository.dart';
import '../data/phone_format.dart';
import '../data/phone_kind.dart';
import '../data/phone_model.dart';
import '../data/phone_repository.dart';

part 'phone_event.dart';
part 'phone_state.dart';

/// Mediates between the phone UI, the [PhoneRepository] (generation) and the
/// [ListExportRepository] (saving the list as a file).
///
/// Like `LicensePlateBloc`, it owns the options (amount, kind, unit of the
/// federation and format). Changing the amount, the kind or the unit while
/// numbers are on screen regenerates them; the format only changes how they
/// are written.
class PhoneBloc extends Bloc<PhoneEvent, PhoneState> {
  PhoneBloc(this._repository, this._exports) : super(const PhoneState()) {
    on<PhoneCountChanged>(_onCountChanged);
    on<PhoneKindChanged>(_onKindChanged);
    on<PhoneUfChanged>(_onUfChanged);
    on<PhoneFormatChanged>(_onFormatChanged);
    on<PhoneRequested>(_onRequested);
    on<PhoneCleared>(_onCleared);
    on<PhoneExportRequested>(_onExportRequested);
  }

  final PhoneRepository _repository;
  final ListExportRepository _exports;

  void _onCountChanged(PhoneCountChanged event, Emitter<PhoneState> emit) {
    final count = event.count.clamp(1, PhoneRepository.maxCount);
    if (count == state.count) return;
    emit(_withOptions(state.copyWith(count: count)));
  }

  void _onKindChanged(PhoneKindChanged event, Emitter<PhoneState> emit) {
    if (event.kind == state.kind) return;
    emit(_withOptions(state.copyWith(kind: event.kind)));
  }

  void _onUfChanged(PhoneUfChanged event, Emitter<PhoneState> emit) {
    if (event.uf == state.uf) return;
    emit(_withOptions(state.copyWith(uf: event.uf, anyUf: event.uf == null)));
  }

  void _onFormatChanged(PhoneFormatChanged event, Emitter<PhoneState> emit) {
    emit(state.copyWith(format: event.format));
  }

  void _onRequested(PhoneRequested event, Emitter<PhoneState> emit) {
    emit(state.copyWith(phones: _generate(state)));
  }

  void _onCleared(PhoneCleared event, Emitter<PhoneState> emit) {
    emit(state.copyWith(phones: const []));
  }

  /// Saves the list that is on screen when the user asks, even if it is
  /// regenerated while the dialog is open.
  Future<void> _onExportRequested(
    PhoneExportRequested event,
    Emitter<PhoneState> emit,
  ) async {
    if (!state.canExport) return;
    final values = state.values;
    final uf = state.uf;

    emit(state.withExport(ExportStatus.saving));
    try {
      final savedTo = await _exports.save(
        fileName: [
          'telefones',
          state.kind.fileName,
          ?uf?.code.toLowerCase(),
        ].join('-'),
        column: 'telefone',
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
  PhoneState _withOptions(PhoneState next) =>
      next.hasValues ? next.copyWith(phones: _generate(next)) : next;

  List<PhoneModel> _generate(PhoneState from) =>
      _repository.generateMany(from.count, from.kind, uf: from.uf);
}

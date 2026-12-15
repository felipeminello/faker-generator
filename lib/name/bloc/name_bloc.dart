import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../shared/data/export_format.dart';
import '../../shared/data/list_export_repository.dart';
import '../data/name_gender.dart';
import '../data/name_model.dart';
import '../data/name_repository.dart';

part 'name_event.dart';
part 'name_state.dart';

/// Mediates between the name UI, the [NameRepository] (generation) and the
/// [ListExportRepository] (saving the list as a file).
///
/// Like `LicensePlateBloc`, it owns the options (amount and gender).
/// Changing either while names are on screen regenerates them.
class NameBloc extends Bloc<NameEvent, NameState> {
  NameBloc(this._repository, this._exports) : super(const NameState()) {
    on<NameCountChanged>(_onCountChanged);
    on<NameGenderChanged>(_onGenderChanged);
    on<NameRequested>(_onRequested);
    on<NameCleared>(_onCleared);
    on<NameExportRequested>(_onExportRequested);
  }

  final NameRepository _repository;
  final ListExportRepository _exports;

  void _onCountChanged(NameCountChanged event, Emitter<NameState> emit) {
    final count = event.count.clamp(1, NameRepository.maxCount);
    if (count == state.count) return;
    emit(_withOptions(state.copyWith(count: count)));
  }

  void _onGenderChanged(NameGenderChanged event, Emitter<NameState> emit) {
    if (event.gender == state.gender) return;
    emit(_withOptions(state.copyWith(gender: event.gender)));
  }

  void _onRequested(NameRequested event, Emitter<NameState> emit) {
    emit(state.copyWith(names: _generate(state)));
  }

  void _onCleared(NameCleared event, Emitter<NameState> emit) {
    emit(state.copyWith(names: const []));
  }

  /// Saves the list that is on screen when the user asks, even if it is
  /// regenerated while the dialog is open.
  Future<void> _onExportRequested(
    NameExportRequested event,
    Emitter<NameState> emit,
  ) async {
    if (!state.canExport) return;
    final values = state.values;
    final gender = state.gender;

    emit(state.withExport(ExportStatus.saving));
    try {
      final savedTo = await _exports.save(
        fileName: 'nomes-${gender.fileName}',
        column: 'nome',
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

  /// Regenerates the names for [next] when some are already on screen.
  NameState _withOptions(NameState next) =>
      next.hasValues ? next.copyWith(names: _generate(next)) : next;

  List<NameModel> _generate(NameState from) =>
      _repository.generateMany(from.count, from.gender);
}

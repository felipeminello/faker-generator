import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../shared/data/export_format.dart';
import '../../shared/data/list_export_repository.dart';
import '../data/email_domain.dart';
import '../data/email_model.dart';
import '../data/email_repository.dart';

part 'email_event.dart';
part 'email_state.dart';

/// Mediates between the email UI, the [EmailRepository] (generation) and the
/// [ListExportRepository] (saving the list as a file).
///
/// Like `NameBloc`, it owns the options (amount and domains). Changing
/// either while addresses are on screen regenerates them.
class EmailBloc extends Bloc<EmailEvent, EmailState> {
  EmailBloc(this._repository, this._exports) : super(const EmailState()) {
    on<EmailCountChanged>(_onCountChanged);
    on<EmailDomainChanged>(_onDomainChanged);
    on<EmailRequested>(_onRequested);
    on<EmailCleared>(_onCleared);
    on<EmailExportRequested>(_onExportRequested);
  }

  final EmailRepository _repository;
  final ListExportRepository _exports;

  void _onCountChanged(EmailCountChanged event, Emitter<EmailState> emit) {
    final count = event.count.clamp(1, EmailRepository.maxCount);
    if (count == state.count) return;
    emit(_withOptions(state.copyWith(count: count)));
  }

  void _onDomainChanged(EmailDomainChanged event, Emitter<EmailState> emit) {
    if (event.domain == state.domain) return;
    emit(_withOptions(state.copyWith(domain: event.domain)));
  }

  void _onRequested(EmailRequested event, Emitter<EmailState> emit) {
    emit(state.copyWith(emails: _generate(state)));
  }

  void _onCleared(EmailCleared event, Emitter<EmailState> emit) {
    emit(state.copyWith(emails: const []));
  }

  /// Saves the list that is on screen when the user asks, even if it is
  /// regenerated while the dialog is open.
  Future<void> _onExportRequested(
    EmailExportRequested event,
    Emitter<EmailState> emit,
  ) async {
    if (!state.canExport) return;
    final values = state.values;
    final domain = state.domain;

    emit(state.withExport(ExportStatus.saving));
    try {
      final savedTo = await _exports.save(
        fileName: 'emails-${domain.fileName}',
        column: 'email',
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

  /// Regenerates the addresses for [next] when some are already on screen.
  EmailState _withOptions(EmailState next) =>
      next.hasValues ? next.copyWith(emails: _generate(next)) : next;

  List<EmailModel> _generate(EmailState from) =>
      _repository.generateMany(from.count, from.domain);
}

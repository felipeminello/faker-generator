part of 'phone_bloc.dart';

/// Events accepted by [PhoneBloc].
sealed class PhoneEvent {
  const PhoneEvent();
}

/// The user typed another amount. Values outside 1 to
/// [PhoneRepository.maxCount] are clamped.
class PhoneCountChanged extends PhoneEvent {
  const PhoneCountChanged(this.count);

  final int count;
}

/// The user picked mobile or landline numbers.
class PhoneKindChanged extends PhoneEvent {
  const PhoneKindChanged(this.kind);

  final PhoneKind kind;
}

/// The user picked the unit of the federation whose area codes the numbers
/// should use, or `null` for any.
class PhoneUfChanged extends PhoneEvent {
  const PhoneUfChanged(this.uf);

  final Uf? uf;
}

/// The user picked how the numbers are written.
class PhoneFormatChanged extends PhoneEvent {
  const PhoneFormatChanged(this.format);

  final PhoneFormat format;
}

/// Requests new numbers using the current options.
class PhoneRequested extends PhoneEvent {
  const PhoneRequested();
}

/// Clears the numbers on screen, keeping the options.
class PhoneCleared extends PhoneEvent {
  const PhoneCleared();
}

/// Saves the numbers on screen as a file in [format], asking the user where.
class PhoneExportRequested extends PhoneEvent {
  const PhoneExportRequested(this.format);

  final ExportFormat format;
}

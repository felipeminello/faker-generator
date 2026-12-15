part of 'name_bloc.dart';

/// Events accepted by [NameBloc].
sealed class NameEvent {
  const NameEvent();
}

/// The user typed another amount. Values outside 1 to
/// [NameRepository.maxCount] are clamped.
class NameCountChanged extends NameEvent {
  const NameCountChanged(this.count);

  final int count;
}

/// The user picked whose first names to use: men's or women's.
class NameGenderChanged extends NameEvent {
  const NameGenderChanged(this.gender);

  final NameGender gender;
}

/// Requests new names using the current options.
class NameRequested extends NameEvent {
  const NameRequested();
}

/// Clears the names on screen, keeping the options.
class NameCleared extends NameEvent {
  const NameCleared();
}

/// Saves the names on screen as a file in [format], asking the user where.
class NameExportRequested extends NameEvent {
  const NameExportRequested(this.format);

  final ExportFormat format;
}

part of 'license_plate_bloc.dart';

/// Events accepted by [LicensePlateBloc].
sealed class LicensePlateEvent {
  const LicensePlateEvent();
}

/// The user typed another amount. Values outside 1 to
/// [LicensePlateRepository.maxCount] are clamped.
class LicensePlateCountChanged extends LicensePlateEvent {
  const LicensePlateCountChanged(this.count);

  final int count;
}

/// The user picked the unit of the federation whose series the plates should
/// use, or `null` for any.
class LicensePlateUfChanged extends LicensePlateEvent {
  const LicensePlateUfChanged(this.uf);

  final Uf? uf;
}

/// The user picked the plate format (`ABC1C34` or `ABC-1234`).
class LicensePlateFormatChanged extends LicensePlateEvent {
  const LicensePlateFormatChanged(this.format);

  final PlateFormat format;
}

/// The user toggled the hyphen of old plates (`ABC-1234` or `ABC1234`).
class LicensePlateHyphenToggled extends LicensePlateEvent {
  const LicensePlateHyphenToggled(this.hyphen);

  final bool hyphen;
}

/// Requests new plates using the current options.
class LicensePlateRequested extends LicensePlateEvent {
  const LicensePlateRequested();
}

/// Clears the plates on screen, keeping the options.
class LicensePlateCleared extends LicensePlateEvent {
  const LicensePlateCleared();
}

/// Saves the plates on screen as a file in [format], asking the user where.
class LicensePlateExportRequested extends LicensePlateEvent {
  const LicensePlateExportRequested(this.format);

  final ExportFormat format;
}

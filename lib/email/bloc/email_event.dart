part of 'email_bloc.dart';

/// Events accepted by [EmailBloc].
sealed class EmailEvent {
  const EmailEvent();
}

/// The user typed another amount. Values outside 1 to
/// [EmailRepository.maxCount] are clamped.
class EmailCountChanged extends EmailEvent {
  const EmailCountChanged(this.count);

  final int count;
}

/// The user picked the domains to use: reserved for tests or of real
/// providers.
class EmailDomainChanged extends EmailEvent {
  const EmailDomainChanged(this.domain);

  final EmailDomain domain;
}

/// Requests new addresses using the current options.
class EmailRequested extends EmailEvent {
  const EmailRequested();
}

/// Clears the addresses on screen, keeping the options.
class EmailCleared extends EmailEvent {
  const EmailCleared();
}

/// Saves the addresses on screen as a file in [format], asking the user
/// where.
class EmailExportRequested extends EmailEvent {
  const EmailExportRequested(this.format);

  final ExportFormat format;
}

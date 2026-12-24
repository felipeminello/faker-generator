part of 'email_bloc.dart';

/// State of the email generator: the options and the addresses they made.
///
/// Like `NameState`, a single class carries the options; the empty state is
/// [emails] being empty.
class EmailState {
  const EmailState({
    this.count = 1,
    this.domain = EmailDomain.reserved,
    this.emails = const [],
    this.export = ExportStatus.idle,
    this.savedTo,
  });

  /// How many addresses each generation makes.
  final int count;

  /// Which domains the addresses use. The reserved ones are the default, so
  /// that reaching a real mailbox takes a deliberate choice.
  final EmailDomain domain;

  /// The addresses on screen; empty before the first generation / after
  /// clearing.
  final List<EmailModel> emails;

  /// Where the last export stands. It survives regenerations, so a second
  /// export cannot start while the save dialog is still open.
  final ExportStatus export;

  /// Where the last export was saved, once it is [ExportStatus.saved].
  final Uri? savedTo;

  /// Whether there are addresses to copy, export or clear.
  bool get hasValues => emails.isNotEmpty;

  /// The addresses, as shown, copied and exported.
  List<String> get values => [for (final email in emails) email.address];

  /// Whether the list can be exported now.
  bool get canExport => hasValues && export != ExportStatus.saving;

  EmailState copyWith({
    int? count,
    EmailDomain? domain,
    List<EmailModel>? emails,
  }) {
    return EmailState(
      count: count ?? this.count,
      domain: domain ?? this.domain,
      emails: emails ?? this.emails,
      export: export,
      savedTo: savedTo,
    );
  }

  /// This state with the export at [status] (and saved to [savedTo]).
  EmailState withExport(ExportStatus status, {Uri? savedTo}) => EmailState(
    count: count,
    domain: domain,
    emails: emails,
    export: status,
    savedTo: savedTo,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EmailState &&
          other.count == count &&
          other.domain == domain &&
          listEquals(other.emails, emails) &&
          other.export == export &&
          other.savedTo == savedTo);

  @override
  int get hashCode =>
      Object.hash(count, domain, Object.hashAll(emails), export, savedTo);

  @override
  String toString() =>
      'EmailState($count, domain: ${domain.name}, emails: $emails, '
      'export: ${export.name})';
}

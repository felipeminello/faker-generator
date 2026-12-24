part of 'phone_bloc.dart';

/// State of the phone generator: the options and the numbers they made.
///
/// Like `LicensePlateState`, a single class carries the options; the empty
/// state is [phones] being empty.
class PhoneState {
  const PhoneState({
    this.count = 1,
    this.kind = PhoneKind.mobile,
    this.uf,
    this.format = PhoneFormat.national,
    this.phones = const [],
    this.export = ExportStatus.idle,
    this.savedTo,
  });

  /// How many numbers each generation makes.
  final int count;

  /// Whether the numbers are mobile or landline ones.
  final PhoneKind kind;

  /// Unit of the federation whose area codes the numbers use, or `null` for
  /// any.
  final Uf? uf;

  /// How the numbers are shown (and copied, and exported).
  final PhoneFormat format;

  /// The numbers on screen; empty before the first generation / after
  /// clearing.
  final List<PhoneModel> phones;

  /// Where the last export stands. It survives regenerations, so a second
  /// export cannot start while the save dialog is still open.
  final ExportStatus export;

  /// Where the last export was saved, once it is [ExportStatus.saved].
  final Uri? savedTo;

  /// Whether there are numbers to copy, export or clear.
  bool get hasValues => phones.isNotEmpty;

  /// The numbers as shown, written in [format].
  List<String> get values => [for (final phone in phones) phone.format(format)];

  /// Whether the list can be exported now.
  bool get canExport => hasValues && export != ExportStatus.saving;

  PhoneState copyWith({
    int? count,
    PhoneKind? kind,
    Uf? uf,
    bool anyUf = false,
    PhoneFormat? format,
    List<PhoneModel>? phones,
  }) {
    return PhoneState(
      count: count ?? this.count,
      kind: kind ?? this.kind,
      uf: anyUf ? null : (uf ?? this.uf),
      format: format ?? this.format,
      phones: phones ?? this.phones,
      export: export,
      savedTo: savedTo,
    );
  }

  /// This state with the export at [status] (and saved to [savedTo]).
  PhoneState withExport(ExportStatus status, {Uri? savedTo}) => PhoneState(
    count: count,
    kind: kind,
    uf: uf,
    format: format,
    phones: phones,
    export: status,
    savedTo: savedTo,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PhoneState &&
          other.count == count &&
          other.kind == kind &&
          other.uf == uf &&
          other.format == format &&
          listEquals(other.phones, phones) &&
          other.export == export &&
          other.savedTo == savedTo);

  @override
  int get hashCode => Object.hash(
    count,
    kind,
    uf,
    format,
    Object.hashAll(phones),
    export,
    savedTo,
  );

  @override
  String toString() =>
      'PhoneState($count, kind: ${kind.name}, uf: ${uf?.code}, '
      'format: ${format.name}, phones: $phones, export: ${export.name})';
}

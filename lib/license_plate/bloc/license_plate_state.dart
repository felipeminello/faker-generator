part of 'license_plate_bloc.dart';

/// State of the plate generator: the options and the plates they made.
///
/// Like `CpfState`, a single class carries the options; the empty state is
/// [plates] being empty.
class LicensePlateState {
  const LicensePlateState({
    this.count = 1,
    this.uf,
    this.format = PlateFormat.mercosul,
    this.hyphen = true,
    this.plates = const [],
    this.export = ExportStatus.idle,
    this.savedTo,
  });

  /// How many plates each generation makes.
  final int count;

  /// Unit of the federation whose series the plates use, or `null` for any.
  final Uf? uf;

  /// How the plates are shown (and copied, and exported).
  final PlateFormat format;

  /// Whether old plates are shown with their hyphen; Mercosul plates have
  /// none.
  final bool hyphen;

  /// The plates on screen; empty before the first generation / after
  /// clearing.
  final List<LicensePlateModel> plates;

  /// Where the last export stands. It survives regenerations, so a second
  /// export cannot start while the save dialog is still open.
  final ExportStatus export;

  /// Where the last export was saved, once it is [ExportStatus.saved].
  final Uri? savedTo;

  /// Whether there are plates to copy, export or clear.
  bool get hasValues => plates.isNotEmpty;

  /// The plates as shown, honoring [format] and [hyphen].
  List<String> get values => [
    for (final plate in plates) plate.format(format, hyphen: hyphen),
  ];

  /// Whether the list can be exported now.
  bool get canExport => hasValues && export != ExportStatus.saving;

  LicensePlateState copyWith({
    int? count,
    Uf? uf,
    bool anyUf = false,
    PlateFormat? format,
    bool? hyphen,
    List<LicensePlateModel>? plates,
  }) {
    return LicensePlateState(
      count: count ?? this.count,
      uf: anyUf ? null : (uf ?? this.uf),
      format: format ?? this.format,
      hyphen: hyphen ?? this.hyphen,
      plates: plates ?? this.plates,
      export: export,
      savedTo: savedTo,
    );
  }

  /// This state with the export at [status] (and saved to [savedTo]).
  LicensePlateState withExport(ExportStatus status, {Uri? savedTo}) =>
      LicensePlateState(
        count: count,
        uf: uf,
        format: format,
        hyphen: hyphen,
        plates: plates,
        export: status,
        savedTo: savedTo,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LicensePlateState &&
          other.count == count &&
          other.uf == uf &&
          other.format == format &&
          other.hyphen == hyphen &&
          listEquals(other.plates, plates) &&
          other.export == export &&
          other.savedTo == savedTo);

  @override
  int get hashCode => Object.hash(
    count,
    uf,
    format,
    hyphen,
    Object.hashAll(plates),
    export,
    savedTo,
  );

  @override
  String toString() =>
      'LicensePlateState($count, uf: ${uf?.code}, format: ${format.name}, '
      'hyphen: $hyphen, plates: $plates, export: ${export.name})';
}

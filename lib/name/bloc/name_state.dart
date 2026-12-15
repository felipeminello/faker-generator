part of 'name_bloc.dart';

/// State of the name generator: the options and the names they made.
///
/// Like `LicensePlateState`, a single class carries the options; the empty
/// state is [names] being empty.
class NameState {
  const NameState({
    this.count = 1,
    this.gender = NameGender.male,
    this.names = const [],
    this.export = ExportStatus.idle,
    this.savedTo,
  });

  /// How many names each generation makes.
  final int count;

  /// Whose first names the names use.
  final NameGender gender;

  /// The names on screen; empty before the first generation / after
  /// clearing.
  final List<NameModel> names;

  /// Where the last export stands. It survives regenerations, so a second
  /// export cannot start while the save dialog is still open.
  final ExportStatus export;

  /// Where the last export was saved, once it is [ExportStatus.saved].
  final Uri? savedTo;

  /// Whether there are names to copy, export or clear.
  bool get hasValues => names.isNotEmpty;

  /// The full names, as shown, copied and exported.
  List<String> get values => [for (final name in names) name.fullName];

  /// Whether the list can be exported now.
  bool get canExport => hasValues && export != ExportStatus.saving;

  NameState copyWith({int? count, NameGender? gender, List<NameModel>? names}) {
    return NameState(
      count: count ?? this.count,
      gender: gender ?? this.gender,
      names: names ?? this.names,
      export: export,
      savedTo: savedTo,
    );
  }

  /// This state with the export at [status] (and saved to [savedTo]).
  NameState withExport(ExportStatus status, {Uri? savedTo}) => NameState(
    count: count,
    gender: gender,
    names: names,
    export: status,
    savedTo: savedTo,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NameState &&
          other.count == count &&
          other.gender == gender &&
          listEquals(other.names, names) &&
          other.export == export &&
          other.savedTo == savedTo);

  @override
  int get hashCode =>
      Object.hash(count, gender, Object.hashAll(names), export, savedTo);

  @override
  String toString() =>
      'NameState($count, gender: ${gender.name}, names: $names, '
      'export: ${export.name})';
}

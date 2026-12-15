import 'package:flutter/foundation.dart';

import 'name_gender.dart';

/// Immutable representation of a generated person's name.
@immutable
class NameModel {
  const NameModel({
    required this.gender,
    required this.firstName,
    required this.surnames,
    this.suffix,
  });

  final NameGender gender;

  /// The given name, possibly a compound one (`Maria Eduarda`).
  final String firstName;

  /// The family names, in order, each with its particle when it has one
  /// (`['Oliveira', 'dos Santos']`).
  final List<String> surnames;

  /// `Filho`, `Júnior` or `Neto`, at the very end; `null` for most names.
  final String? suffix;

  /// The name as written in a document: `João Pedro Oliveira dos Santos`.
  String get fullName => [firstName, ...surnames, ?suffix].join(' ');

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NameModel &&
          other.gender == gender &&
          other.firstName == firstName &&
          listEquals(other.surnames, surnames) &&
          other.suffix == suffix);

  @override
  int get hashCode =>
      Object.hash(gender, firstName, Object.hashAll(surnames), suffix);

  @override
  String toString() => 'NameModel($fullName)';
}

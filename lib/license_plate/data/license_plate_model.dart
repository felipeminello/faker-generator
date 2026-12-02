import 'plate_format.dart';

/// Immutable representation of a generated plate: its series and its
/// number, which together read the same in both [PlateFormat]s.
class LicensePlateModel {
  const LicensePlateModel(this.letters, this.number)
    : assert(number >= 1 && number <= 9999);

  /// The three letters of the series (`ABC`).
  final String letters;

  /// The number of the old plate, 1 to 9999 (`0000` is never issued).
  final int number;

  /// The four digits of the old plate (`0042`).
  String get digits => '$number'.padLeft(4, '0');

  /// The old gray plate, with its hyphen: `ABC-1234`.
  String get old => '$letters-$digits';

  /// The Mercosul plate: the old one with the number's second digit as a
  /// letter (0 is A, 1 is B... 9 is J), `ABC1C34`.
  String get mercosul =>
      '$letters${digits[0]}${mercosulLetters[int.parse(digits[1])]}'
      '${digits.substring(2)}';

  /// The plate written in [format]; [hyphen] only applies to old plates.
  String format(PlateFormat format, {bool hyphen = true}) => switch (format) {
    PlateFormat.mercosul => mercosul,
    PlateFormat.old => hyphen ? old : '$letters$digits',
  };

  /// The letters that stand for 0 to 9 in a Mercosul plate's fifth position.
  static const mercosulLetters = 'ABCDEFGHIJ';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LicensePlateModel &&
          other.letters == letters &&
          other.number == number);

  @override
  int get hashCode => Object.hash(letters, number);

  @override
  String toString() => 'LicensePlateModel($old)';
}

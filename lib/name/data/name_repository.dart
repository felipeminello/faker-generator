import 'dart:math';

import 'brazilian_names.dart';
import 'name_gender.dart';
import 'name_model.dart';

/// Generates Brazilian names in the usual shape: a first name (possibly a
/// compound one) followed by one or two family names, the mother's and then
/// the father's, some with their particle (`da Silva`, `dos Santos`).
///
/// The parts are drawn at random from [BrazilianNames], so a generated name
/// may well belong to a real person, but says nothing about one.
class NameRepository {
  NameRepository({Random? random}) : _random = random ?? Random.secure();

  final Random _random;

  /// Largest batch [generateMany] makes.
  static const maxCount = 1000;

  /// How often a name has two family names instead of one.
  static const twoSurnamesChance = 0.8;

  /// How often a family name that may take a particle is written with it.
  static const particleChance = 0.3;

  /// How often a man's name ends in `Filho`, `Júnior` or `Neto`.
  static const suffixChance = 0.04;

  /// The first names [gender] draws from.
  static List<String> firstNames(NameGender gender) => switch (gender) {
    NameGender.male => BrazilianNames.male,
    NameGender.female => BrazilianNames.female,
  };

  /// How many different names of [gender] there are with two family names
  /// written without particles: a floor for everything [generate] can make.
  static int combinations(NameGender gender) {
    final surnames = BrazilianNames.surnames.length;
    return firstNames(gender).length * surnames * (surnames - 1);
  }

  /// Returns a freshly generated name of [gender].
  NameModel generate(NameGender gender) {
    final first = _pick(firstNames(gender));
    final count = _random.nextDouble() < twoSurnamesChance ? 2 : 1;
    final surnames = <String>[];
    while (surnames.length < count) {
      final surname = _pick(BrazilianNames.surnames);
      if (!surnames.contains(surname)) surnames.add(surname);
    }

    return NameModel(
      gender: gender,
      firstName: first,
      surnames: [for (final surname in surnames) _withParticle(surname)],
      suffix: gender == NameGender.male && _random.nextDouble() < suffixChance
          ? _pick(BrazilianNames.maleSuffixes)
          : null,
    );
  }

  /// Returns [count] names of [gender] (see [generate]), no two written
  /// alike.
  List<NameModel> generateMany(int count, NameGender gender) {
    final names = <String, NameModel>{};
    while (names.length < count) {
      final name = generate(gender);
      names.putIfAbsent(name.fullName, () => name);
    }
    return names.values.toList();
  }

  String _withParticle(String surname) {
    final particle = BrazilianNames.particles[surname];
    if (particle == null) return surname;
    final written =
        BrazilianNames.alwaysWithParticle.contains(surname) ||
        _random.nextDouble() < particleChance;
    return written ? '$particle $surname' : surname;
  }

  T _pick<T>(List<T> values) => values[_random.nextInt(values.length)];
}

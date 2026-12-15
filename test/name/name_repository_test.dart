import 'dart:math';

import 'package:fake_generator/name/data/brazilian_names.dart';
import 'package:fake_generator/name/data/name_gender.dart';
import 'package:fake_generator/name/data/name_model.dart';
import 'package:fake_generator/name/data/name_repository.dart';
import 'package:flutter_test/flutter_test.dart';

/// A capitalized word (`Conceição`, `Müller`) or a lowercase particle.
final _word = RegExp(r'^(\p{Lu}\p{Ll}+|da|das|de|do|dos)$', unicode: true);

/// The particle at the start of a family name (`dos Santos`).
final _particle = RegExp(r'^(da|de|do|dos) ');

void main() {
  group('BrazilianNames', () {
    test('has plenty of names, none repeated', () {
      for (final (label, list, minimum) in [
        ('male', BrazilianNames.male, 200),
        ('female', BrazilianNames.female, 200),
        ('surnames', BrazilianNames.surnames, 200),
      ]) {
        expect(list.length, greaterThanOrEqualTo(minimum), reason: label);
        expect(list.toSet(), hasLength(list.length), reason: label);
      }
    });

    test('no first name is in both lists', () {
      expect(
        BrazilianNames.male.toSet().intersection(BrazilianNames.female.toSet()),
        isEmpty,
      );
    });

    test('every entry is written as a name', () {
      for (final name in [
        ...BrazilianNames.male,
        ...BrazilianNames.female,
        ...BrazilianNames.surnames,
      ]) {
        expect(name.split(' ').every(_word.hasMatch), isTrue, reason: name);
        expect(name.split(' ').first, isNot(matches(r'^d')), reason: name);
      }
    });

    test('particles only belong to listed family names', () {
      final surnames = BrazilianNames.surnames.toSet();
      expect(surnames.containsAll(BrazilianNames.particles.keys), isTrue);
      expect(
        BrazilianNames.particles.keys.toSet().containsAll(
          BrazilianNames.alwaysWithParticle,
        ),
        isTrue,
      );
      expect(
        BrazilianNames.particles.values.toSet(),
        everyElement(isIn(['da', 'de', 'do', 'dos'])),
      );
    });
  });

  group('NameModel', () {
    test('writes the full name in order', () {
      const name = NameModel(
        gender: NameGender.male,
        firstName: 'João Pedro',
        surnames: ['Oliveira', 'dos Santos'],
        suffix: 'Filho',
      );
      expect(name.fullName, 'João Pedro Oliveira dos Santos Filho');
      expect(
        const NameModel(
          gender: NameGender.female,
          firstName: 'Ana',
          surnames: ['Silva'],
        ).fullName,
        'Ana Silva',
      );
    });
  });

  group('NameRepository', () {
    test('offers millions of combinations of each gender', () {
      for (final gender in NameGender.values) {
        expect(
          NameRepository.combinations(gender),
          greaterThan(10000000),
          reason: gender.name,
        );
      }
    });

    for (final gender in NameGender.values) {
      test('draws ${gender.name} names from the right lists', () {
        final repository = NameRepository(random: Random(1));
        final firstNames = NameRepository.firstNames(gender).toSet();

        for (var i = 0; i < 2000; i++) {
          final name = repository.generate(gender);
          expect(name.gender, gender);
          expect(firstNames, contains(name.firstName));
          expect(name.surnames, hasLength(inInclusiveRange(1, 2)));
          expect(name.surnames.toSet(), hasLength(name.surnames.length));
          for (final surname in name.surnames) {
            final bare = surname.replaceFirst(_particle, '');
            expect(BrazilianNames.surnames, contains(bare), reason: surname);
            if (bare != surname) {
              expect(surname, '${BrazilianNames.particles[bare]} $bare');
            }
            if (BrazilianNames.alwaysWithParticle.contains(bare)) {
              expect(surname, isNot(bare), reason: 'needs its particle');
            }
          }
          if (gender == NameGender.female) expect(name.suffix, isNull);
          if (name.suffix != null) {
            expect(BrazilianNames.maleSuffixes, contains(name.suffix));
          }
        }
      });
    }

    test('mixes one and two family names, particles and suffixes', () {
      final repository = NameRepository(random: Random(7));
      final names = [
        for (var i = 0; i < 2000; i++) repository.generate(NameGender.male),
      ];

      expect(names.where((name) => name.surnames.length == 1), isNotEmpty);
      expect(names.where((name) => name.surnames.length == 2), isNotEmpty);
      expect(
        names.where((name) => name.surnames.any((s) => s.startsWith('d'))),
        isNotEmpty,
      );
      expect(names.where((name) => name.suffix != null), isNotEmpty);
      expect(
        names.map((name) => name.firstName).toSet().length,
        greaterThan(150),
      );
    });

    test('generateMany returns the amount asked for, all distinct', () {
      final repository = NameRepository(random: Random(3));
      final names = repository.generateMany(
        NameRepository.maxCount,
        NameGender.female,
      );

      expect(names, hasLength(NameRepository.maxCount));
      expect(names.map((name) => name.fullName).toSet(), hasLength(1000));
      expect(names.every((name) => name.gender == NameGender.female), isTrue);
    });
  });
}

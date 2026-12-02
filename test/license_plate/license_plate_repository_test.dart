import 'dart:math';

import 'package:fake_generator/cpf/data/uf.dart';
import 'package:fake_generator/license_plate/data/license_plate_model.dart';
import 'package:fake_generator/license_plate/data/license_plate_repository.dart';
import 'package:fake_generator/license_plate/data/plate_format.dart';
import 'package:fake_generator/license_plate/data/plate_series.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PlateSeries', () {
    test('indexOf and lettersAt are inverses', () {
      expect(PlateSeries.indexOf('AAA'), 0);
      expect(PlateSeries.indexOf('AAZ'), 25);
      expect(PlateSeries.indexOf('ABA'), 26);
      expect(PlateSeries.indexOf('ZZZ'), 17575);
      for (final letters in ['AAA', 'BEZ', 'GKI', 'RIO', 'ZZZ']) {
        expect(PlateSeries.lettersAt(PlateSeries.indexOf(letters)), letters);
      }
    });

    test('the table runs from AAA without gaps or overlaps', () {
      var next = 0;
      for (final series in PlateSeries.all) {
        expect(
          PlateSeries.indexOf(series.first),
          next,
          reason: '${series.first} should follow the previous run',
        );
        expect(series.size, greaterThan(0), reason: series.first);
        next = PlateSeries.indexOf(series.last) + 1;
      }
      expect(PlateSeries.all.last.last, 'RKV');
    });

    test('every unit of the federation has series', () {
      for (final uf in Uf.values) {
        expect(PlateSeries.of(uf), isNotEmpty, reason: uf.code);
      }
    });

    test('ufOf reads the state off well-known series', () {
      expect(PlateSeries.ufOf('AAA'), Uf.pr);
      expect(PlateSeries.ufOf('BFA'), Uf.sp);
      expect(PlateSeries.ufOf('GKI'), Uf.sp);
      expect(PlateSeries.ufOf('GKJ'), Uf.mg);
      expect(PlateSeries.ufOf('KMF'), Uf.rj);
      expect(PlateSeries.ufOf('RIO'), Uf.rj);
      expect(PlateSeries.ufOf('JDP'), Uf.df);
      expect(PlateSeries.ufOf('ZZZ'), isNull);
    });

    test('[] walks the run', () {
      const series = PlateSeries('AZY', 'BAB', Uf.pr);
      expect(series.size, 4);
      expect(
        [for (var i = 0; i < series.size; i++) series[i]],
        ['AZY', 'AZZ', 'BAA', 'BAB'],
      );
    });
  });

  group('LicensePlateModel', () {
    test('writes the old plate and converts it to Mercosul', () {
      const plate = LicensePlateModel('ABC', 1234);
      expect(plate.old, 'ABC-1234');
      expect(plate.mercosul, 'ABC1C34');
      expect(plate.format(PlateFormat.old, hyphen: false), 'ABC1234');
      expect(plate.format(PlateFormat.mercosul, hyphen: true), 'ABC1C34');
    });

    test('pads the number and maps every second digit', () {
      expect(const LicensePlateModel('XYZ', 7).old, 'XYZ-0007');
      expect(const LicensePlateModel('XYZ', 7).mercosul, 'XYZ0A07');
      for (var digit = 0; digit <= 9; digit++) {
        final plate = LicensePlateModel('ABC', 1000 + digit * 100 + 1);
        expect(plate.mercosul[4], 'ABCDEFGHIJ'[digit]);
      }
      expect(const LicensePlateModel('ABC', 9999).mercosul, 'ABC9J99');
    });
  });

  group('LicensePlateRepository', () {
    final mercosul = RegExp(r'^[A-Z]{3}\d[A-J]\d{2}$');
    final old = RegExp(r'^[A-Z]{3}-\d{4}$');

    test('plates of any state come from the table and skip 0000', () {
      final repo = LicensePlateRepository();
      for (var i = 0; i < 2000; i++) {
        final plate = repo.generate();
        expect(plate.number, inInclusiveRange(1, 9999));
        expect(plate.digits, isNot('0000'));
        expect(PlateSeries.ufOf(plate.letters), isNotNull, reason: '$plate');
        expect(plate.mercosul, matches(mercosul));
        expect(plate.old, matches(old));
      }
    });

    for (final uf in Uf.values) {
      test('${uf.code}: plates use its own series', () {
        final repo = LicensePlateRepository();
        for (var i = 0; i < 200; i++) {
          final plate = repo.generate(uf: uf);
          expect(PlateSeries.ufOf(plate.letters), uf, reason: '$plate');
        }
      });
    }

    test('reaches every run of a state', () {
      final repo = LicensePlateRepository(random: Random(1));
      final runs = PlateSeries.of(Uf.sp);
      final seen = <PlateSeries>{};
      for (var i = 0; i < 5000 && seen.length < runs.length; i++) {
        final letters = repo.generate(uf: Uf.sp).letters;
        seen.addAll(runs.where((series) => series.contains(letters)));
      }
      expect(seen, hasLength(runs.length));
    });

    test('is deterministic with a seeded Random', () {
      final a = LicensePlateRepository(random: Random(7)).generate(uf: Uf.rj);
      final b = LicensePlateRepository(random: Random(7)).generate(uf: Uf.rj);
      expect(a, b);
    });

    test('generateMany returns that many distinct plates', () {
      final plates = LicensePlateRepository().generateMany(
        LicensePlateRepository.maxCount,
        uf: Uf.rr,
      );

      expect(plates, hasLength(LicensePlateRepository.maxCount));
      expect(plates.toSet(), hasLength(LicensePlateRepository.maxCount));
      for (final plate in plates) {
        expect(PlateSeries.ufOf(plate.letters), Uf.rr);
      }
    });
  });
}

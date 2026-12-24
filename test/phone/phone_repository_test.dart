import 'dart:math';

import 'package:fake_generator/cpf/data/uf.dart';
import 'package:fake_generator/phone/data/area_codes.dart';
import 'package:fake_generator/phone/data/phone_format.dart';
import 'package:fake_generator/phone/data/phone_kind.dart';
import 'package:fake_generator/phone/data/phone_model.dart';
import 'package:fake_generator/phone/data/phone_repository.dart';
import 'package:fake_generator/phone/presentation/phone_options.dart';
import 'package:flutter_test/flutter_test.dart';

/// What the subscriber's number of each kind looks like.
final _subscriber = {
  PhoneKind.mobile: RegExp(r'^9[6-9]\d{7}$'),
  PhoneKind.landline: RegExp(r'^[2-5]\d{7}$'),
};

void main() {
  group('AreaCodes', () {
    test('has the 67 codes in use, each in a single state', () {
      expect(AreaCodes.byUf.keys, unorderedEquals(Uf.values));
      expect(AreaCodes.all, hasLength(67));
      expect(AreaCodes.all.toSet(), hasLength(67));
      // No code has a zero, and these were never assigned.
      expect(AreaCodes.all.every((code) => code % 10 != 0), isTrue);
      expect(AreaCodes.all, everyElement(inInclusiveRange(11, 99)));
      for (final unused in [23, 25, 26, 29, 36, 39, 52, 56, 57, 58, 59, 72]) {
        expect(AreaCodes.all, isNot(contains(unused)));
      }
    });

    test('lists the codes of a state in order', () {
      for (final uf in Uf.values) {
        final codes = AreaCodes.of(uf);
        expect(codes, isNotEmpty, reason: uf.code);
        expect(codes, [...codes]..sort(), reason: uf.code);
      }
      expect(AreaCodes.of(Uf.rj), [21, 22, 24]);
      expect(AreaCodes.of(null), AreaCodes.all);
    });

    test('are described in words', () {
      expect(PhoneOptions.describeAreaCodes(Uf.df), 'DDD 61');
      expect(PhoneOptions.describeAreaCodes(Uf.am), 'DDDs 92 e 97');
      expect(PhoneOptions.describeAreaCodes(Uf.es), 'DDDs 27 e 28');
      expect(PhoneOptions.describeAreaCodes(Uf.rj), 'DDDs 21, 22 e 24');
      expect(PhoneOptions.describeAreaCodes(Uf.sp), 'DDDs 11 a 19');
    });
  });

  group('PhoneModel', () {
    test('writes a mobile number in every format', () {
      const phone = PhoneModel(11, '987654321');
      expect(phone.format(PhoneFormat.national), '(11) 98765-4321');
      expect(phone.format(PhoneFormat.international), '+55 11 98765-4321');
      expect(phone.format(PhoneFormat.e164), '+5511987654321');
      expect(phone.format(PhoneFormat.digits), '11987654321');
    });

    test('writes a landline number in every format', () {
      const phone = PhoneModel(21, '31234567');
      expect(phone.format(PhoneFormat.national), '(21) 3123-4567');
      expect(phone.format(PhoneFormat.international), '+55 21 3123-4567');
      expect(phone.format(PhoneFormat.e164), '+552131234567');
      expect(phone.format(PhoneFormat.digits), '2131234567');
    });
  });

  group('PhoneRepository', () {
    for (final kind in PhoneKind.values) {
      test('draws ${kind.name} numbers with the codes of any state', () {
        final repository = PhoneRepository(random: Random(1));
        final phones = [
          for (var i = 0; i < 5000; i++) repository.generate(kind),
        ];

        for (final phone in phones) {
          expect(phone.subscriber, matches(_subscriber[kind]!));
        }
        // Enough draws for every code to come up.
        expect(
          phones.map((phone) => phone.areaCode).toSet(),
          AreaCodes.all.toSet(),
        );
        // And every first digit the kind allows.
        final digit = kind == PhoneKind.mobile ? 1 : 0;
        expect(
          phones.map((phone) => phone.subscriber[digit]).toSet(),
          hasLength(4),
        );
      });
    }

    test('only uses the codes of the chosen state', () {
      final repository = PhoneRepository(random: Random(2));
      for (final uf in Uf.values) {
        for (var i = 0; i < 50; i++) {
          expect(
            AreaCodes.of(uf),
            contains(repository.generate(PhoneKind.mobile, uf: uf).areaCode),
          );
        }
      }
    });

    test('generateMany returns the amount asked for, all distinct', () {
      final phones = PhoneRepository(
        random: Random(3),
      ).generateMany(PhoneRepository.maxCount, PhoneKind.landline, uf: Uf.df);

      expect(phones, hasLength(PhoneRepository.maxCount));
      expect(phones.toSet(), hasLength(PhoneRepository.maxCount));
      expect(phones.every((phone) => phone.areaCode == 61), isTrue);
    });
  });
}

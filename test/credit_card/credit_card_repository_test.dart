import 'dart:math';

import 'package:fake_generator/credit_card/data/card_brand.dart';
import 'package:fake_generator/credit_card/data/credit_card_model.dart';
import 'package:fake_generator/credit_card/data/credit_card_repository.dart';
import 'package:flutter_test/flutter_test.dart';

/// Validates [digits] with the Luhn algorithm, written independently of the
/// repository: doubling every second digit counted from the check digit.
bool passesLuhn(String digits) {
  var sum = 0;
  for (var i = 0; i < digits.length; i++) {
    var digit = int.parse(digits[digits.length - 1 - i]);
    if (i.isOdd) {
      digit *= 2;
      if (digit > 9) digit -= 9;
    }
    sum += digit;
  }
  return sum % 10 == 0;
}

void main() {
  group('CreditCardRepository', () {
    test('checkDigit matches well-known test numbers', () {
      for (final number in [
        '4111111111111111', // Visa
        '5555555555554444', // Mastercard
        '2223003122003222', // Mastercard, 2-series
        '378282246310005', // American Express
        '30569309025904', // Diners Club
        '6011111111111117', // Discover
        '3530111333300000', // JCB
        '6062825624254001', // Hipercard
      ]) {
        final base = number.substring(0, number.length - 1);
        expect(
          CreditCardRepository.checkDigit(base),
          int.parse(number[number.length - 1]),
          reason: number,
        );
      }
    });

    for (final brand in CardBrand.values) {
      test('${brand.label}: length, prefix and Luhn check digit', () {
        final repo = CreditCardRepository();
        for (var i = 0; i < 300; i++) {
          final card = repo.generate(brand);
          expect(card.brand, brand);
          expect(card.digits, matches(RegExp('^\\d{${brand.length}}\$')));
          expect(passesLuhn(card.digits), isTrue, reason: card.digits);
          expect(brand.matchesPrefix(card.digits), isTrue, reason: card.digits);
          // Never readable as another brand (Elo BINs inside Visa's "4").
          for (final other in CardBrand.values) {
            if (other == brand) continue;
            expect(
              other.matchesPrefix(card.digits),
              isFalse,
              reason: '${card.digits} also looks like ${other.label}',
            );
          }
        }
      });
    }

    test('is deterministic with a seeded Random', () {
      final a = CreditCardRepository(random: Random(7)).generate(CardBrand.elo);
      final b = CreditCardRepository(random: Random(7)).generate(CardBrand.elo);
      expect(a, b);
    });

    test('generateMany returns that many distinct numbers', () {
      final cards = CreditCardRepository().generateMany(
        CreditCardRepository.maxCount,
        CardBrand.hipercard,
      );

      expect(cards, hasLength(CreditCardRepository.maxCount));
      expect(cards.toSet(), hasLength(CreditCardRepository.maxCount));
      for (final card in cards) {
        expect(card.digits, startsWith('606282'));
        expect(passesLuhn(card.digits), isTrue);
      }
    });
  });

  group('CreditCardModel', () {
    test("groups the digits as the brand's cards are printed", () {
      expect(
        const CreditCardModel(CardBrand.visa, '4111111111111111').formatted,
        '4111 1111 1111 1111',
      );
      expect(
        const CreditCardModel(CardBrand.amex, '378282246310005').formatted,
        '3782 822463 10005',
      );
      expect(
        const CreditCardModel(CardBrand.diners, '30569309025904').formatted,
        '3056 930902 5904',
      );
    });
  });

  group('CardBrand', () {
    test('groups add up to the length', () {
      for (final brand in CardBrand.values) {
        expect(
          brand.groups.reduce((a, b) => a + b),
          brand.length,
          reason: brand.label,
        );
      }
    });

    test('both ends of every range have the same number of digits', () {
      for (final brand in CardBrand.values) {
        for (final (first, last) in brand.ranges) {
          expect('$first'.length, '$last'.length, reason: brand.label);
          expect(first, lessThanOrEqualTo(last), reason: brand.label);
        }
      }
    });
  });
}

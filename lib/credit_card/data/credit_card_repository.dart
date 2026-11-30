import 'dart:math';

import 'card_brand.dart';
import 'credit_card_model.dart';

/// Generates card numbers that pass the Luhn check, with the prefix and the
/// length of the chosen brand. They belong to no issued card.
class CreditCardRepository {
  CreditCardRepository({Random? random}) : _random = random ?? Random.secure();

  final Random _random;

  /// Largest batch [generateMany] makes.
  static const maxCount = 1000;

  /// Returns a freshly generated number of [brand].
  ///
  /// The prefix is drawn from one of the brand's ranges (each range equally
  /// likely, then a prefix inside it), the rest is random, and the last digit
  /// is the Luhn check digit. Numbers that would also match another brand's
  /// prefix (Elo BINs inside Visa's "4") are skipped.
  CreditCardModel generate(CardBrand brand) {
    final others = [
      for (final other in CardBrand.values)
        if (other != brand) other,
    ];
    while (true) {
      final (first, last) = brand.ranges[_random.nextInt(brand.ranges.length)];
      final prefix = '${first + _random.nextInt(last - first + 1)}';
      final body = StringBuffer(prefix);
      while (body.length < brand.length - 1) {
        body.write(_random.nextInt(10));
      }
      final base = body.toString();
      if (others.any((other) => other.matchesPrefix(base))) continue;
      return CreditCardModel(brand, '$base${checkDigit(base)}');
    }
  }

  /// Returns [count] distinct numbers of [brand] (see [generate]).
  List<CreditCardModel> generateMany(int count, CardBrand brand) {
    final cards = <CreditCardModel>{};
    while (cards.length < count) {
      cards.add(generate(brand));
    }
    return cards.toList();
  }

  /// The Luhn check digit that completes [base], a card number without its
  /// last digit.
  ///
  /// Every second digit from the right of [base] is doubled (minus 9 when
  /// that goes past 9); the check digit brings the sum to a multiple of 10.
  static int checkDigit(String base) {
    var sum = 0;
    var double = true;
    for (var i = base.length - 1; i >= 0; i--) {
      var digit = int.parse(base[i]);
      if (double) {
        digit *= 2;
        if (digit > 9) digit -= 9;
      }
      sum += digit;
      double = !double;
    }
    return (10 - sum % 10) % 10;
  }
}

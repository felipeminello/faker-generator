import 'card_brand.dart';

/// Immutable representation of a generated card number.
class CreditCardModel {
  const CreditCardModel(this.brand, this.digits);

  final CardBrand brand;

  /// The raw digits, check digit included (no spaces).
  final String digits;

  /// The number split in the brand's groups: `4111 1111 1111 1111`, or
  /// `3782 822463 10005` for American Express.
  String get formatted {
    final parts = <String>[];
    var start = 0;
    for (final size in brand.groups) {
      parts.add(digits.substring(start, start + size));
      start += size;
    }
    return parts.join(' ');
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CreditCardModel &&
          other.brand == brand &&
          other.digits == digits);

  @override
  int get hashCode => Object.hash(brand, digits);

  @override
  String toString() => 'CreditCardModel(${brand.name}, $formatted)';
}

/// Card brands the generator knows, with the prefixes (BIN ranges) their
/// numbers start with, their length and how they are grouped when printed.
///
/// The ranges are public issuer identification ranges. Some Elo BINs sit
/// inside Visa's "4": `CreditCardRepository` skips them for Visa, so every
/// number matches the prefixes of its own brand only.
enum CardBrand {
  visa(
    'Visa',
    length: 16,
    groups: [4, 4, 4, 4],
    ranges: [(4, 4)],
    prefixHint: 'começa com 4',
  ),
  mastercard(
    'Mastercard',
    length: 16,
    groups: [4, 4, 4, 4],
    ranges: [(51, 55), (2221, 2720)],
    prefixHint: 'começa com 51 a 55 ou 2221 a 2720',
  ),
  elo(
    'Elo',
    length: 16,
    groups: [4, 4, 4, 4],
    ranges: [
      (401178, 401179),
      (431274, 431274),
      (438935, 438935),
      (451416, 451416),
      (457393, 457393),
      (457631, 457632),
      (504175, 504175),
      (506699, 506778),
      (509000, 509999),
      (627780, 627780),
      (636297, 636297),
      (636368, 636368),
      (650031, 650033),
      (650035, 650051),
      (650405, 650439),
      (650485, 650538),
      (650541, 650598),
      (650700, 650718),
      (650720, 650727),
      (650901, 650978),
      (651652, 651679),
      (655000, 655019),
      (655021, 655058),
    ],
    prefixHint: 'BINs da Elo, como 509xxx, 636368 e 650xxx',
  ),
  amex(
    'American Express',
    length: 15,
    groups: [4, 6, 5],
    ranges: [(34, 34), (37, 37)],
    prefixHint: 'começa com 34 ou 37',
  ),
  hipercard(
    'Hipercard',
    length: 16,
    groups: [4, 4, 4, 4],
    ranges: [(606282, 606282)],
    prefixHint: 'começa com 606282',
  ),
  diners(
    'Diners Club',
    length: 14,
    groups: [4, 6, 4],
    ranges: [(300, 305), (36, 36), (38, 39)],
    prefixHint: 'começa com 300 a 305, 36, 38 ou 39',
  ),
  discover(
    'Discover',
    length: 16,
    groups: [4, 4, 4, 4],
    ranges: [(6011, 6011), (644, 649)],
    prefixHint: 'começa com 6011 ou 644 a 649',
  ),
  jcb(
    'JCB',
    length: 16,
    groups: [4, 4, 4, 4],
    ranges: [(3528, 3589)],
    prefixHint: 'começa com 3528 a 3589',
  );

  const CardBrand(
    this.label, {
    required this.length,
    required this.groups,
    required this.ranges,
    required this.prefixHint,
  });

  /// Name shown in the brand picker.
  final String label;

  /// How many digits a number of this brand has, check digit included.
  final int length;

  /// Digits per group when the number is printed with spaces; they add up to
  /// [length].
  final List<int> groups;

  /// Inclusive ranges of prefixes the numbers start with. Both ends of a
  /// range have the same number of digits.
  final List<(int, int)> ranges;

  /// Where the numbers start, in Portuguese, for the picker's helper text.
  final String prefixHint;

  /// Whether [digits] starts with one of this brand's prefixes.
  bool matchesPrefix(String digits) {
    for (final (first, last) in ranges) {
      final size = '$first'.length;
      if (digits.length < size) continue;
      final prefix = int.parse(digits.substring(0, size));
      if (prefix >= first && prefix <= last) return true;
    }
    return false;
  }
}

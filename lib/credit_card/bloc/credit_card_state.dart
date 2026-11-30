part of 'credit_card_bloc.dart';

/// State of the card number generator: the options and the numbers they
/// made.
///
/// Like `CpfState`, a single class carries the options; the empty state is
/// [cards] being empty.
class CreditCardState {
  const CreditCardState({
    this.count = 1,
    this.brand = CardBrand.visa,
    this.masked = true,
    this.cards = const [],
    this.export = ExportStatus.idle,
    this.savedTo,
  });

  /// How many numbers each generation makes.
  final int count;

  /// The brand the numbers belong to.
  final CardBrand brand;

  /// Whether the numbers are shown (and copied, and exported) in groups.
  final bool masked;

  /// The numbers on screen; empty before the first generation / after
  /// clearing.
  final List<CreditCardModel> cards;

  /// Where the last export stands. It survives regenerations, so a second
  /// export cannot start while the save dialog is still open.
  final ExportStatus export;

  /// Where the last export was saved, once it is [ExportStatus.saved].
  final Uri? savedTo;

  /// Whether there are numbers to copy, export or clear.
  bool get hasValues => cards.isNotEmpty;

  /// The numbers as shown, honoring [masked].
  List<String> get values => [
    for (final card in cards) masked ? card.formatted : card.digits,
  ];

  /// Whether the list can be exported now.
  bool get canExport => hasValues && export != ExportStatus.saving;

  CreditCardState copyWith({
    int? count,
    CardBrand? brand,
    bool? masked,
    List<CreditCardModel>? cards,
  }) {
    return CreditCardState(
      count: count ?? this.count,
      brand: brand ?? this.brand,
      masked: masked ?? this.masked,
      cards: cards ?? this.cards,
      export: export,
      savedTo: savedTo,
    );
  }

  /// This state with the export at [status] (and saved to [savedTo]).
  CreditCardState withExport(ExportStatus status, {Uri? savedTo}) =>
      CreditCardState(
        count: count,
        brand: brand,
        masked: masked,
        cards: cards,
        export: status,
        savedTo: savedTo,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CreditCardState &&
          other.count == count &&
          other.brand == brand &&
          other.masked == masked &&
          listEquals(other.cards, cards) &&
          other.export == export &&
          other.savedTo == savedTo);

  @override
  int get hashCode =>
      Object.hash(count, brand, masked, Object.hashAll(cards), export, savedTo);

  @override
  String toString() =>
      'CreditCardState($count, brand: ${brand.name}, masked: $masked, '
      'cards: $cards, export: ${export.name})';
}

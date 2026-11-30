part of 'credit_card_bloc.dart';

/// Events accepted by [CreditCardBloc].
sealed class CreditCardEvent {
  const CreditCardEvent();
}

/// The user typed another amount. Values outside 1 to
/// [CreditCardRepository.maxCount] are clamped.
class CreditCardCountChanged extends CreditCardEvent {
  const CreditCardCountChanged(this.count);

  final int count;
}

/// The user picked the brand the numbers should belong to.
class CreditCardBrandChanged extends CreditCardEvent {
  const CreditCardBrandChanged(this.brand);

  final CardBrand brand;
}

/// The user toggled the spacing (`4111 1111 1111 1111` or
/// `4111111111111111`).
class CreditCardMaskToggled extends CreditCardEvent {
  const CreditCardMaskToggled(this.masked);

  final bool masked;
}

/// Requests new numbers using the current options.
class CreditCardRequested extends CreditCardEvent {
  const CreditCardRequested();
}

/// Clears the numbers on screen, keeping the options.
class CreditCardCleared extends CreditCardEvent {
  const CreditCardCleared();
}

/// Saves the numbers on screen as a file in [format], asking the user where.
class CreditCardExportRequested extends CreditCardEvent {
  const CreditCardExportRequested(this.format);

  final ExportFormat format;
}

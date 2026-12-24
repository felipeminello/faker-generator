/// How a phone number is written. Every number can be written in all of
/// them, so switching formats never changes the numbers.
enum PhoneFormat {
  /// `(11) 98765-4321`
  national('Nacional'),

  /// `+55 11 98765-4321`
  international('Internacional'),

  /// `+5511987654321`, the format SMS and WhatsApp APIs take.
  e164('E.164'),

  /// `11987654321`
  digits('Só dígitos');

  const PhoneFormat(this.label);

  /// Name shown in the format picker.
  final String label;
}

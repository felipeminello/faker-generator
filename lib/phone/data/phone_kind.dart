/// The two kinds of Brazilian phone line, told apart by the number's length
/// and first digit.
enum PhoneKind {
  /// Nine digits, the first of them a 9 (`98765-4321`).
  mobile('Celular', fileName: 'celulares'),

  /// Eight digits, starting with 2 to 5 (`3123-4567`).
  landline('Fixo', fileName: 'fixos');

  const PhoneKind(this.label, {required this.fileName});

  /// Name shown in the kind picker.
  final String label;

  /// How the kind appears in an exported file's name (`telefones-fixos`).
  final String fileName;
}

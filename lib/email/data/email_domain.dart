/// Which domains the generated addresses use.
enum EmailDomain {
  /// The domains RFC 2606 reserves for examples. Nobody can own a mailbox
  /// there, so a message sent by mistake reaches no one.
  reserved(
    'De teste',
    fileName: 'teste',
    domains: ['example.com', 'example.net', 'example.org'],
    separators: ['.', '_', '-', ''],
  ),

  /// Webmail providers popular in Brazil, where an address may be someone's.
  /// The separators are the ones Gmail, the strictest of them, allows.
  providers(
    'Provedores',
    fileName: 'provedores',
    domains: [
      'gmail.com',
      'hotmail.com',
      'outlook.com',
      'yahoo.com.br',
      'icloud.com',
      'uol.com.br',
      'bol.com.br',
      'terra.com.br',
    ],
    separators: ['.', ''],
  );

  const EmailDomain(
    this.label, {
    required this.fileName,
    required this.domains,
    required this.separators,
  });

  /// Name shown in the domain picker.
  final String label;

  /// How the choice appears in an exported file's name (`emails-teste`).
  final String fileName;

  /// What may come after the `@`.
  final List<String> domains;

  /// What may come between the first and the family name.
  final List<String> separators;
}

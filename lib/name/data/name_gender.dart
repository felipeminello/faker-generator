/// The gender whose first names a generated name uses.
enum NameGender {
  male('Masculino', fileName: 'masculinos'),
  female('Feminino', fileName: 'femininos');

  const NameGender(this.label, {required this.fileName});

  /// Name shown in the gender picker.
  final String label;

  /// How the gender appears in an exported file's name (`nomes-femininos`).
  final String fileName;
}

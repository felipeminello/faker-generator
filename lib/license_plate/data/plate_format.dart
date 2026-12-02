/// The two Brazilian plate formats. Every plate can be written in either:
/// the Mercosul one is the old one with its number's second digit turned into
/// a letter, which is how old plates are converted.
enum PlateFormat {
  /// Issued since 2018 (nationwide since 2020): three letters, a digit, a
  /// letter and two digits, with no hyphen (`ABC1C34`).
  mercosul('Mercosul', fileName: 'mercosul'),

  /// The gray plate of 1990–2018: three letters and four digits
  /// (`ABC-1234`).
  old('Antiga (cinza)', fileName: 'antigas');

  const PlateFormat(this.label, {required this.fileName});

  /// Name shown in the format picker.
  final String label;

  /// How the format appears in an exported file's name.
  final String fileName;
}

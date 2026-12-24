import 'package:material_ui/material_ui.dart';

import '../../shared/presentation/count_field.dart';
import '../data/brazilian_names.dart';
import '../data/name_gender.dart';
import '../data/name_repository.dart';

/// Gender and amount of the names to generate.
class NameOptions extends StatelessWidget {
  const NameOptions({
    super.key,
    required this.count,
    required this.gender,
    required this.onCountChanged,
    required this.onGenderChanged,
  });

  final int count;
  final NameGender gender;
  final ValueChanged<int> onCountChanged;
  final ValueChanged<NameGender> onGenderChanged;

  /// How many names of [gender] can come out, in words: "232 prenomes
  /// masculinos e 226 sobrenomes: mais de 11 milhões de combinações".
  static String describeCombinations(NameGender gender) {
    final firstNames = NameRepository.firstNames(gender).length;
    final adjective = switch (gender) {
      NameGender.male => 'masculinos',
      NameGender.female => 'femininos',
    };
    final millions = NameRepository.combinations(gender) ~/ 1000000;
    return '$firstNames prenomes $adjective e '
        '${BrazilianNames.surnames.length} sobrenomes: mais de $millions '
        'milhões de combinações.';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SegmentedButton<NameGender>(
          segments: [
            for (final value in NameGender.values)
              ButtonSegment(
                value: value,
                label: Text(value.label),
                icon: Icon(switch (value) {
                  NameGender.male => Icons.male,
                  NameGender.female => Icons.female,
                }),
              ),
          ],
          selected: {gender},
          showSelectedIcon: false,
          onSelectionChanged: (selection) => onGenderChanged(selection.first),
        ),
        const SizedBox(height: 8),
        Text(
          describeCombinations(gender),
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 16),
        CountField(
          label: 'Quantidade de nomes',
          count: count,
          min: 1,
          max: NameRepository.maxCount,
          onChanged: onCountChanged,
        ),
      ],
    );
  }
}

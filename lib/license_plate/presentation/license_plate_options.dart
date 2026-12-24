import 'package:material_ui/material_ui.dart';

import '../../cpf/data/uf.dart';
import '../../shared/presentation/count_field.dart';
import '../data/license_plate_repository.dart';
import '../data/plate_format.dart';
import '../data/plate_series.dart';

/// Format, amount, unit of the federation and hyphen of the plates to
/// generate.
class LicensePlateOptions extends StatelessWidget {
  const LicensePlateOptions({
    super.key,
    required this.count,
    required this.uf,
    required this.format,
    required this.hyphen,
    required this.onCountChanged,
    required this.onUfChanged,
    required this.onFormatChanged,
    required this.onHyphenToggled,
  });

  final int count;

  /// `null` for any unit of the federation.
  final Uf? uf;

  final PlateFormat format;
  final bool hyphen;
  final ValueChanged<int> onCountChanged;
  final ValueChanged<Uf?> onUfChanged;
  final ValueChanged<PlateFormat> onFormatChanged;
  final ValueChanged<bool> onHyphenToggled;

  /// The series [uf] was allocated, in words: "BFA a GKI e QSN a QSZ", or
  /// the first two and how many more.
  static String describeSeries(Uf uf) {
    final runs = [
      for (final series in PlateSeries.of(uf))
        series.size == 1 ? series.first : '${series.first} a ${series.last}',
    ];
    return switch (runs.length) {
      1 => 'Série ${runs.single}',
      2 => 'Séries ${runs.first} e ${runs.last}',
      3 => 'Séries ${runs[0]}, ${runs[1]} e ${runs[2]}',
      _ => 'Séries ${runs[0]}, ${runs[1]} e mais ${runs.length - 2} faixas',
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final uf = this.uf;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SegmentedButton<PlateFormat>(
          segments: [
            for (final value in PlateFormat.values)
              ButtonSegment(value: value, label: Text(value.label)),
          ],
          selected: {format},
          showSelectedIcon: false,
          onSelectionChanged: (selection) => onFormatChanged(selection.first),
        ),
        const SizedBox(height: 8),
        Text(
          switch (format) {
            PlateFormat.mercosul =>
              'O padrão desde 2018, como ABC1C34: o 2º algarismo da placa '
                  'antiga vira letra (0 = A, 1 = B… 9 = J).',
            PlateFormat.old =>
              'A placa cinza de 1990 a 2018, como ABC-1234: três letras e '
                  'quatro algarismos.',
          },
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 16),
        CountField(
          label: 'Quantidade de placas',
          count: count,
          min: 1,
          max: LicensePlateRepository.maxCount,
          onChanged: onCountChanged,
        ),
        const SizedBox(height: 16),
        InputDecorator(
          decoration: InputDecoration(
            labelText: 'Estado',
            helperText: uf == null
                ? 'As três letras indicam o estado onde o veículo foi '
                      'emplacado'
                : describeSeries(uf),
            helperMaxLines: 2,
            border: const OutlineInputBorder(),
            isDense: true,
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<Uf?>(
              value: uf,
              isDense: true,
              isExpanded: true,
              items: [
                const DropdownMenuItem(child: Text('Qualquer estado')),
                for (final value in Uf.values)
                  DropdownMenuItem(
                    value: value,
                    child: Text('${value.code} · ${value.fullName}'),
                  ),
              ],
              onChanged: onUfChanged,
            ),
          ),
        ),
        if (format == PlateFormat.old) ...[
          const SizedBox(height: 4),
          SwitchListTile(
            value: hyphen,
            onChanged: onHyphenToggled,
            contentPadding: EdgeInsets.zero,
            title: const Text('Com hífen'),
            subtitle: Text(hyphen ? 'ABC-1234' : 'ABC1234'),
          ),
        ],
      ],
    );
  }
}

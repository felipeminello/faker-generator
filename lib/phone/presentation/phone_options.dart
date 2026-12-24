import 'package:material_ui/material_ui.dart';

import '../../cpf/data/uf.dart';
import '../../shared/presentation/count_field.dart';
import '../data/area_codes.dart';
import '../data/phone_format.dart';
import '../data/phone_kind.dart';
import '../data/phone_model.dart';
import '../data/phone_repository.dart';

/// Kind, amount, unit of the federation and format of the phone numbers to
/// generate.
class PhoneOptions extends StatelessWidget {
  const PhoneOptions({
    super.key,
    required this.count,
    required this.kind,
    required this.uf,
    required this.format,
    required this.onCountChanged,
    required this.onKindChanged,
    required this.onUfChanged,
    required this.onFormatChanged,
  });

  final int count;
  final PhoneKind kind;

  /// `null` for any unit of the federation.
  final Uf? uf;

  final PhoneFormat format;
  final ValueChanged<int> onCountChanged;
  final ValueChanged<PhoneKind> onKindChanged;
  final ValueChanged<Uf?> onUfChanged;
  final ValueChanged<PhoneFormat> onFormatChanged;

  /// The area codes of [uf], in words: "DDD 61", "DDDs 11 a 19" or
  /// "DDDs 21, 22 e 24".
  static String describeAreaCodes(Uf uf) {
    final codes = AreaCodes.of(uf);
    if (codes.length == 1) return 'DDD ${codes.single}';
    if (codes.length > 2 && codes.last - codes.first == codes.length - 1) {
      return 'DDDs ${codes.first} a ${codes.last}';
    }
    return 'DDDs ${codes.sublist(0, codes.length - 1).join(', ')} '
        'e ${codes.last}';
  }

  /// A number of [kind] to show what a format looks like.
  static PhoneModel _example(PhoneKind kind) => switch (kind) {
    PhoneKind.mobile => const PhoneModel(11, '987654321'),
    PhoneKind.landline => const PhoneModel(11, '31234567'),
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final uf = this.uf;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SegmentedButton<PhoneKind>(
          segments: [
            for (final value in PhoneKind.values)
              ButtonSegment(
                value: value,
                label: Text(value.label),
                icon: Icon(switch (value) {
                  PhoneKind.mobile => Icons.smartphone,
                  PhoneKind.landline => Icons.phone,
                }),
              ),
          ],
          selected: {kind},
          showSelectedIcon: false,
          onSelectionChanged: (selection) => onKindChanged(selection.first),
        ),
        const SizedBox(height: 8),
        Text(
          switch (kind) {
            PhoneKind.mobile =>
              'Nove dígitos depois do DDD: o 9 inicial e mais oito, '
                  'começando de 6 a 9.',
            PhoneKind.landline =>
              'Oito dígitos depois do DDD, começando de 2 a 5.',
          },
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 16),
        CountField(
          label: 'Quantidade de telefones',
          count: count,
          min: 1,
          max: PhoneRepository.maxCount,
          onChanged: onCountChanged,
        ),
        const SizedBox(height: 16),
        InputDecorator(
          decoration: InputDecoration(
            labelText: 'Estado',
            helperText: uf == null
                ? 'O DDD indica o estado do telefone'
                : describeAreaCodes(uf),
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
        const SizedBox(height: 16),
        InputDecorator(
          decoration: InputDecoration(
            labelText: 'Formato',
            helperText: 'Como ${_example(kind).format(format)}',
            border: const OutlineInputBorder(),
            isDense: true,
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<PhoneFormat>(
              value: format,
              isDense: true,
              isExpanded: true,
              items: [
                for (final value in PhoneFormat.values)
                  DropdownMenuItem(value: value, child: Text(value.label)),
              ],
              onChanged: (value) {
                if (value != null) onFormatChanged(value);
              },
            ),
          ),
        ),
      ],
    );
  }
}

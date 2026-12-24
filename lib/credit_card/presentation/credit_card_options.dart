import 'package:material_ui/material_ui.dart';

import '../../shared/presentation/count_field.dart';
import '../data/card_brand.dart';
import '../data/credit_card_repository.dart';

/// Brand, amount and spacing of the card numbers to generate.
class CreditCardOptions extends StatelessWidget {
  const CreditCardOptions({
    super.key,
    required this.count,
    required this.brand,
    required this.masked,
    required this.onCountChanged,
    required this.onBrandChanged,
    required this.onMaskToggled,
  });

  final int count;
  final CardBrand brand;
  final bool masked;
  final ValueChanged<int> onCountChanged;
  final ValueChanged<CardBrand> onBrandChanged;
  final ValueChanged<bool> onMaskToggled;

  /// A well-known test number grouped like [brand]'s, for the spacing switch.
  static String _example(CardBrand brand) => switch (brand.length) {
    15 => '3782 822463 10005',
    14 => '3056 930902 5904',
    _ => '4111 1111 1111 1111',
  };

  @override
  Widget build(BuildContext context) {
    final example = _example(brand);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InputDecorator(
          decoration: InputDecoration(
            labelText: 'Bandeira',
            helperText: '${brand.length} dígitos, ${brand.prefixHint}',
            helperMaxLines: 2,
            border: const OutlineInputBorder(),
            isDense: true,
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<CardBrand>(
              value: brand,
              isDense: true,
              isExpanded: true,
              items: [
                for (final value in CardBrand.values)
                  DropdownMenuItem(value: value, child: Text(value.label)),
              ],
              onChanged: (value) {
                if (value != null) onBrandChanged(value);
              },
            ),
          ),
        ),
        const SizedBox(height: 16),
        CountField(
          label: 'Quantidade de cartões',
          count: count,
          min: 1,
          max: CreditCardRepository.maxCount,
          onChanged: onCountChanged,
        ),
        const SizedBox(height: 4),
        SwitchListTile(
          value: masked,
          onChanged: onMaskToggled,
          contentPadding: EdgeInsets.zero,
          title: const Text('Com espaços'),
          subtitle: Text(masked ? example : example.replaceAll(' ', '')),
        ),
      ],
    );
  }
}

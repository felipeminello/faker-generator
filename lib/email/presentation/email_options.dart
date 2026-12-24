import 'package:material_ui/material_ui.dart';

import '../../shared/presentation/count_field.dart';
import '../data/email_domain.dart';
import '../data/email_repository.dart';

/// Domains and amount of the email addresses to generate.
class EmailOptions extends StatelessWidget {
  const EmailOptions({
    super.key,
    required this.count,
    required this.domain,
    required this.onCountChanged,
    required this.onDomainChanged,
  });

  final int count;
  final EmailDomain domain;
  final ValueChanged<int> onCountChanged;
  final ValueChanged<EmailDomain> onDomainChanged;

  /// What picking [domain] means, under the picker.
  static String describeDomain(EmailDomain domain) => switch (domain) {
    EmailDomain.reserved =>
      '${domain.domains.join(', ')}: reservados para exemplos (RFC 2606), '
          'não têm caixa postal de ninguém.',
    EmailDomain.providers =>
      '${domain.domains.join(', ')}: o endereço pode existir, então não '
          'envie mensagens para ele.',
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SegmentedButton<EmailDomain>(
          segments: [
            for (final value in EmailDomain.values)
              ButtonSegment(value: value, label: Text(value.label)),
          ],
          selected: {domain},
          showSelectedIcon: false,
          onSelectionChanged: (selection) => onDomainChanged(selection.first),
        ),
        const SizedBox(height: 8),
        Text(
          describeDomain(domain),
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 16),
        CountField(
          label: 'Quantidade de e-mails',
          count: count,
          min: 1,
          max: EmailRepository.maxCount,
          onChanged: onCountChanged,
        ),
      ],
    );
  }
}

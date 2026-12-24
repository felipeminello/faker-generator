import 'package:material_ui/material_ui.dart';

import 'copy_to_clipboard.dart';
import 'responsive.dart';

/// "Gerar / Copiar / Limpar" action bar shared by every generator feature.
///
/// A feature whose result is not text can swap "Copiar" for another
/// [secondaryAction] (the QR Code page downloads an image instead), and one
/// can add an [extraAction] next to it (the CPF and CNPJ lists are exported
/// there).
///
/// On wide windows the three actions sit side by side; on phones they stack,
/// so the generate button keeps its full width instead of being squeezed
/// until its label wraps one letter per line. They also stack in the narrow
/// start pane of a `TwoPaneLayout` when there are four of them (CPF, CNPJ).
class GeneratorActions extends StatelessWidget {
  const GeneratorActions({
    super.key,
    required this.value,
    required this.onGenerate,
    required this.onClear,
    this.generateLabel = 'Gerar',
    this.regenerateLabel = 'Gerar novo',
    this.generateIcon = Icons.refresh,
    this.onCopied,
    this.secondaryAction,
    this.extraAction,
  });

  /// The currently generated value, or `null` when there is nothing to copy.
  final String? value;

  final VoidCallback onGenerate;
  final VoidCallback onClear;

  /// Label for the generate button while nothing has been generated yet.
  final String generateLabel;

  /// Label for the generate button once there is a value on screen.
  final String regenerateLabel;

  /// Icon of the generate button (the video page turns it into a stop
  /// button while it renders).
  final IconData generateIcon;

  /// Called when the user copies [value] with the copy button.
  final VoidCallback? onCopied;

  /// Shown instead of the copy button when set.
  final GeneratorSecondaryAction? secondaryAction;

  /// Shown between the copy (or [secondaryAction]) button and the clear one.
  final Widget? extraAction;

  @override
  Widget build(BuildContext context) {
    final hasValue = value != null;

    final generate = FilledButton.icon(
      onPressed: onGenerate,
      icon: Icon(generateIcon),
      label: Text(hasValue ? regenerateLabel : generateLabel),
    );
    final secondary = secondaryAction;
    final copy = secondary != null
        ? OutlinedButton.icon(
            onPressed: secondary.onPressed,
            icon: Icon(secondary.icon),
            label: Text(secondary.label),
          )
        : OutlinedButton.icon(
            onPressed: hasValue
                ? () {
                    copyToClipboard(context, value!);
                    onCopied?.call();
                  }
                : null,
            icon: const Icon(Icons.copy),
            label: const Text('Copiar'),
          );
    final clear = IconButton.outlined(
      onPressed: hasValue ? onClear : null,
      tooltip: 'Limpar',
      icon: const Icon(Icons.close),
    );

    return LayoutBuilder(
      builder: (context, constraints) => _stacks(context, constraints)
          ? _stacked(generate, copy, clear)
          : _inRow(generate, copy, clear),
    );
  }

  /// Width a row needs with [extraAction] in it: "Gerar novos", "Copiar",
  /// "Exportar" and the clear button.
  static const double _rowWithExtraWidth = 520;

  bool _stacks(BuildContext context, BoxConstraints constraints) =>
      isCompact(context) ||
      (extraAction != null && constraints.maxWidth < _rowWithExtraWidth);

  Widget _stacked(Widget generate, Widget copy, Widget clear) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(height: 48, child: generate),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: SizedBox(height: 48, child: copy)),
            if (extraAction case final extra?) ...[
              const SizedBox(width: 12),
              Expanded(child: SizedBox(height: 48, child: extra)),
            ],
            const SizedBox(width: 12),
            clear,
          ],
        ),
      ],
    );
  }

  Widget _inRow(Widget generate, Widget copy, Widget clear) {
    return Row(
      children: [
        Expanded(child: generate),
        const SizedBox(width: 12),
        copy,
        if (extraAction case final extra?) ...[
          const SizedBox(width: 12),
          extra,
        ],
        const SizedBox(width: 12),
        clear,
      ],
    );
  }
}

/// An action that takes the place of "Copiar" in [GeneratorActions].
class GeneratorSecondaryAction {
  const GeneratorSecondaryAction({
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  final String label;
  final IconData icon;

  /// `null` disables the button.
  final VoidCallback? onPressed;
}

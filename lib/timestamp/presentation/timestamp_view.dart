import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../shared/presentation/copy_to_clipboard.dart';
import '../../shared/presentation/feature_header.dart';
import '../../shared/presentation/monospace.dart';
import '../../shared/presentation/responsive.dart';
import '../../shared/presentation/two_pane_layout.dart';
import '../data/timestamp_model.dart';

/// Presentation widget for the timestamp converter.
///
/// Like `CronView` it holds no business logic: `TimestampPage` passes the
/// text and what it means, and receives the user's intent through callbacks.
/// The date picker lives here, since it only hands back the picked date.
class TimestampView extends StatelessWidget {
  const TimestampView({
    super.key,
    required this.input,
    required this.zone,
    required this.timestamp,
    required this.error,
    required this.now,
    required this.onInputChanged,
    required this.onZoneChanged,
    required this.onNow,
    required this.onDatePicked,
    required this.onClear,
  });

  /// The text as typed.
  final String input;

  /// How a date typed without an offset is read.
  final TimestampZone zone;

  /// The converted instant, when the text is recognized.
  final TimestampModel? timestamp;

  /// Why the text is not recognized, when it is not.
  final TimestampFormatException? error;

  /// The current time, while the clock runs.
  final TimestampNow? now;

  final ValueChanged<String> onInputChanged;
  final ValueChanged<TimestampZone> onZoneChanged;
  final VoidCallback onNow;

  /// Receives a date and time picked on the local clock.
  final ValueChanged<DateTime> onDatePicked;

  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final timestamp = this.timestamp;
    final now = this.now;

    final controls = <Widget>[
      const FeatureHeader(
        icon: Icons.timer,
        title: 'Timestamp',
        description:
            'Timestamp Unix em data, em vários formatos, e data em timestamp. '
            'Cole ou digite: o formato é reconhecido sozinho.',
      ),
      const SizedBox(height: 20),
      if (now != null) ...[_Clock(now: now), const SizedBox(height: 16)],
      _Input(
        text: input,
        helper: timestamp?.interpretation,
        error: error?.message,
        onChanged: onInputChanged,
        onPickDate: () => _pickDate(context),
      ),
      if (timestamp?.readIn != null) ...[
        const SizedBox(height: 12),
        _ZoneChoice(zone: zone, onChanged: onZoneChanged),
      ],
    ];
    final actions = _Actions(
      hasInput: input.trim().isNotEmpty,
      onNow: onNow,
      onPaste: _paste,
      onClear: onClear,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        if (useTwoPanes(constraints)) {
          return TwoPaneLayout(
            controls: controls,
            actions: actions,
            result: SingleChildScrollView(
              child: timestamp == null
                  ? _Examples(onPicked: onInputChanged)
                  : _Formats(timestamp: timestamp),
            ),
          );
        }

        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Padding(
              padding: pagePadding(context),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Only the actions are pinned; the formats make the page
                  // taller than any window.
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          ...controls,
                          const SizedBox(height: 16),
                          if (timestamp == null)
                            _Examples(onPicked: onInputChanged)
                          else
                            _Formats(timestamp: timestamp),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  actions,
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  /// Replaces the text with what is on the clipboard, if it holds text.
  Future<void> _paste() async {
    final pasted = (await Clipboard.getData(Clipboard.kTextPlain))?.text;
    if (pasted != null && pasted.trim().isNotEmpty) onInputChanged(pasted);
  }

  /// Asks for a date, then a time, starting from the instant on screen.
  Future<void> _pickDate(BuildContext context) async {
    final first = DateTime(1);
    final last = DateTime(9999, 12, 31);
    var initial =
        timestamp?.localWallTime ?? now?.localWallTime ?? DateTime.now();
    if (initial.year < first.year || initial.year > last.year) {
      initial = now?.localWallTime ?? DateTime.now();
    }

    final date = await showDatePicker(
      context: context,
      initialDate: DateTime(initial.year, initial.month, initial.day),
      firstDate: first,
      lastDate: last,
      helpText: 'Escolha a data',
      cancelText: 'Cancelar',
      confirmText: 'Próximo',
      fieldLabelText: 'Data',
    );
    if (date == null || !context.mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: initial.hour, minute: initial.minute),
      helpText: 'Escolha o horário',
      cancelText: 'Cancelar',
      confirmText: 'OK',
      hourLabelText: 'Hora',
      minuteLabelText: 'Minuto',
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (time == null) return;

    onDatePicked(
      DateTime(date.year, date.month, date.day, time.hour, time.minute),
    );
  }
}

/// The current Unix time, ticking, with the local date under it.
class _Clock extends StatelessWidget {
  const _Clock({required this.now});

  final TimestampNow now;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 4, 12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Row(
        children: [
          Icon(Icons.schedule, color: theme.colorScheme.primary),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Agora',
                  style: theme.textTheme.labelMedium?.copyWith(color: muted),
                ),
                Text(
                  '${now.seconds}',
                  key: const Key('timestamp-clock'),
                  style: theme.textTheme.titleLarge
                      ?.merge(monospaceFont)
                      .copyWith(
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                ),
                Text(
                  now.local,
                  style: theme.textTheme.bodySmall?.copyWith(color: muted),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => copyToClipboard(context, '${now.seconds}'),
            tooltip: 'Copiar timestamp atual',
            icon: const Icon(Icons.copy, size: 20),
          ),
        ],
      ),
    );
  }
}

/// Single-line field kept in sync with the text held by the Bloc.
class _Input extends StatefulWidget {
  const _Input({
    required this.text,
    required this.helper,
    required this.error,
    required this.onChanged,
    required this.onPickDate,
  });

  final String text;

  /// What was recognized, under the field.
  final String? helper;

  /// Why the text is not recognized, under the field in red.
  final String? error;

  final ValueChanged<String> onChanged;
  final VoidCallback onPickDate;

  @override
  State<_Input> createState() => _InputState();
}

class _InputState extends State<_Input> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.text,
  );

  @override
  void didUpdateWidget(_Input oldWidget) {
    super.didUpdateWidget(oldWidget);
    // "Agora", "Colar", the examples, the calendar and "Limpar" replace the
    // text in the Bloc; mirror them here. While typing, the two agree.
    if (widget.text != _controller.text) {
      _controller.value = TextEditingValue(
        text: widget.text,
        selection: TextSelection.collapsed(offset: widget.text.length),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      autocorrect: false,
      enableSuggestions: false,
      textInputAction: TextInputAction.done,
      style: monospaceFont,
      decoration: InputDecoration(
        labelText: 'Timestamp ou data',
        hintText: '1700000000 ou 27/11/2026 10:30',
        helperText: widget.helper,
        errorText: widget.error,
        errorMaxLines: 3,
        border: const OutlineInputBorder(),
        suffixIcon: IconButton(
          onPressed: widget.onPickDate,
          tooltip: 'Escolher no calendário',
          icon: const Icon(Icons.calendar_month),
        ),
      ),
      onChanged: widget.onChanged,
    );
  }
}

/// "Ler a data como: [Horário local] [UTC]", under the helper text that
/// already says the date has no offset.
class _ZoneChoice extends StatelessWidget {
  const _ZoneChoice({required this.zone, required this.onChanged});

  final TimestampZone zone;
  final ValueChanged<TimestampZone> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Wrap(
      spacing: 12,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          'Ler a data como:',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        SegmentedButton<TimestampZone>(
          segments: [
            for (final zone in TimestampZone.values)
              ButtonSegment(value: zone, label: Text(zone.label)),
          ],
          selected: {zone},
          showSelectedIcon: false,
          onSelectionChanged: (selected) => onChanged(selected.single),
        ),
      ],
    );
  }
}

/// The empty state: one input of each kind, to try with a tap.
class _Examples extends StatelessWidget {
  const _Examples({required this.onPicked});

  final ValueChanged<String> onPicked;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return _Panel(
      title: 'Experimente',
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final example in timestampExamples)
              ActionChip(
                label: Text(example, style: monospaceFont),
                onPressed: () => onPicked(example),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          'Também vale SQL, data por extenso, o Date.toString() do '
          'JavaScript e timestamps em micro ou nanossegundos. Datas sem fuso '
          'horário são lidas no horário local, ou em UTC, se você preferir.',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

/// The Unix timestamps and the dates: one card under the other, or side by
/// side where there is room for both (the result pane of a wide window).
class _Formats extends StatelessWidget {
  const _Formats({required this.timestamp});

  final TimestampModel timestamp;

  /// Narrower than this, each card's values would wrap line after line.
  static const _sideBySideWidth = 760.0;

  @override
  Widget build(BuildContext context) {
    final unix = _FormatGroup(title: 'Timestamp Unix', formats: timestamp.unix);
    final dates = _FormatGroup(title: 'Data e hora', formats: timestamp.dates);

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= _sideBySideWidth) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 2, child: unix),
              const SizedBox(width: 16),
              Expanded(flex: 3, child: dates),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [unix, const SizedBox(height: 16), dates],
        );
      },
    );
  }
}

/// A titled card of formats, one per row.
class _FormatGroup extends StatelessWidget {
  const _FormatGroup({required this.title, required this.formats});

  final String title;
  final List<TimestampFormat> formats;

  @override
  Widget build(BuildContext context) {
    return _Panel(
      title: title,
      children: [
        for (final (index, format) in formats.indexed) ...[
          if (index > 0) const Divider(height: 1),
          _FormatRow(format: format),
        ],
      ],
    );
  }
}

/// Label, selectable value, note and a copy button.
class _FormatRow extends StatelessWidget {
  const _FormatRow({required this.format});

  final TimestampFormat format;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final note = format.note;
    final valueStyle = format.prose
        ? theme.textTheme.bodyLarge
        : theme.textTheme.bodyLarge?.merge(monospaceFont);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  format.label,
                  style: theme.textTheme.labelMedium?.copyWith(color: muted),
                ),
                const SizedBox(height: 2),
                SelectableText(format.value, style: valueStyle),
                if (note != null)
                  Text(
                    note,
                    style: theme.textTheme.bodySmall?.copyWith(color: muted),
                  ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => copyToClipboard(context, format.value),
            tooltip: 'Copiar ${format.label}',
            icon: const Icon(Icons.copy, size: 20),
          ),
        ],
      ),
    );
  }
}

/// Outlined card with a title, like the cron editor's panels.
class _Panel extends StatelessWidget {
  const _Panel({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // A Card (and not a plain Container) so the chips and buttons have a
    // Material ancestor to paint their ink on.
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: theme.colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          isCompact(context) ? 12 : 20,
          16,
          isCompact(context) ? 4 : 12,
          isCompact(context) ? 10 : 12,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            ...children,
          ],
        ),
      ),
    );
  }
}

/// "Agora / Colar / Limpar", laid out like `GeneratorActions`.
class _Actions extends StatelessWidget {
  const _Actions({
    required this.hasInput,
    required this.onNow,
    required this.onPaste,
    required this.onClear,
  });

  final bool hasInput;
  final VoidCallback onNow;
  final VoidCallback onPaste;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final now = FilledButton.icon(
      onPressed: onNow,
      icon: const Icon(Icons.update),
      label: const Text('Agora'),
    );
    final paste = OutlinedButton.icon(
      onPressed: onPaste,
      icon: const Icon(Icons.content_paste),
      label: const Text('Colar'),
    );
    final clear = IconButton.outlined(
      onPressed: hasInput ? onClear : null,
      tooltip: 'Limpar',
      icon: const Icon(Icons.close),
    );

    if (isCompact(context)) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(height: 48, child: now),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: SizedBox(height: 48, child: paste)),
              const SizedBox(width: 12),
              clear,
            ],
          ),
        ],
      );
    }

    return Row(
      children: [
        Expanded(child: now),
        const SizedBox(width: 12),
        paste,
        const SizedBox(width: 12),
        clear,
      ],
    );
  }
}

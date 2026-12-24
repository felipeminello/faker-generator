import 'dart:math';

import 'package:material_ui/material_ui.dart';

/// Keeps a strip at the foot of [child] (a tool's page) where its alerts
/// (snack bars) show, so they never cover the page's buttons and fields and
/// the app stays usable while one is on screen.
///
/// The page gets its own [ScaffoldMessenger] and [Scaffold]: the snack bars
/// it shows are laid out against the page rather than the window, so on
/// desktop they sit under the page, centered on it, and leave the side
/// navigation alone (it keeps the whole height of the window).
class AlertFooter extends StatelessWidget {
  const AlertFooter({super.key, required this.child});

  final Widget child;

  /// Height of the strip: a one-line snack bar (48) with [_margin] above and
  /// below it.
  static const double height = 48 + 2 * _margin;

  /// Widest an alert gets, so it reads as a message rather than a bar
  /// across a desktop window.
  static const double maxAlertWidth = 640;

  static const double _margin = 8;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return LayoutBuilder(
      builder: (context, constraints) => Theme(
        data: theme.copyWith(
          snackBarTheme: theme.snackBarTheme.copyWith(
            behavior: SnackBarBehavior.floating,
            width: min(constraints.maxWidth - 2 * _margin, maxAlertWidth),
            // With a width, only the vertical margins apply.
            insetPadding: const EdgeInsets.symmetric(vertical: _margin),
          ),
        ),
        child: ScaffoldMessenger(
          child: Scaffold(
            primary: false,
            body: Column(
              children: [
                Expanded(child: child),
                const Divider(height: 1),
                const SizedBox(height: height),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

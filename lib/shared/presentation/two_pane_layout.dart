import 'package:material_ui/material_ui.dart';

/// Width of the page (the area beside the navigation) from which a tool is
/// laid out in two panes, side by side, instead of one centered column.
///
/// A 1280×720 window leaves about 1040 pixels beside the side panel; 880
/// keeps two panes there while the 800×600 window (with a rail) stays in one
/// column.
const double kTwoPaneWidth = 880;

/// Height below which the two panes would be too short to be of use, so the
/// page keeps its single scrolling column.
const double kTwoPaneMinHeight = 400;

/// Whether a page given [constraints] gets the [TwoPaneLayout].
bool useTwoPanes(BoxConstraints constraints) =>
    constraints.maxWidth >= kTwoPaneWidth &&
    constraints.maxHeight >= kTwoPaneMinHeight;

/// Layout for landscape windows (16:9 monitors, laptops): the tool's header,
/// options and actions in a start pane, and the result filling the rest of
/// the window beside them.
///
/// A single 640-pixel column left most of a wide window empty and pushed the
/// result below the fold of a short one, so the user had to scroll between
/// the options and what they produce. Here both are on screen at once, the
/// actions stay pinned under the options, and the result gets the full
/// height of the window, so a list, a QR Code or an image can use it.
class TwoPaneLayout extends StatelessWidget {
  const TwoPaneLayout({
    super.key,
    required this.controls,
    required this.actions,
    required this.result,
    this.scrollControls = true,
  });

  /// The header and the inputs, top to bottom.
  ///
  /// They scroll when taller than the window, unless [scrollControls] is
  /// false: then they get a bounded height, and one of them can fill it
  /// (wrapped in [Expanded]).
  final List<Widget> controls;

  /// Pinned at the foot of the start pane.
  final Widget actions;

  /// The end pane. It gets the whole height of the page, and scrolls on its
  /// own when it needs to.
  final Widget result;

  final bool scrollControls;

  /// Beyond this the panes would be too far apart to read as one tool.
  static const double maxWidth = 1440;

  static const double _padding = 24;
  static const double _gap = 24;

  @override
  Widget build(BuildContext context) {
    final controls = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: this.controls,
    );

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: maxWidth),
        child: Padding(
          padding: const EdgeInsets.all(_padding),
          child: LayoutBuilder(
            builder: (context, constraints) {
              // Wide enough for the options and the action row, never so
              // wide that the result is squeezed.
              final startWidth = (constraints.maxWidth * 0.38).clamp(
                360.0,
                480.0,
              );

              return Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    width: startWidth,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: scrollControls
                              ? SingleChildScrollView(child: controls)
                              : controls,
                        ),
                        const SizedBox(height: 16),
                        actions,
                      ],
                    ),
                  ),
                  const SizedBox(width: _gap),
                  Expanded(child: result),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

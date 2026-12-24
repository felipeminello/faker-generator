import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../cnpj/presentation/cnpj_page.dart';
import '../../cpf/presentation/cpf_page.dart';
import '../../credit_card/presentation/credit_card_page.dart';
import '../../cron/presentation/cron_page.dart';
import '../../email/presentation/email_page.dart';
import '../../image_generator/presentation/image_generator_page.dart';
import '../../license_plate/presentation/license_plate_page.dart';
import '../../lorem/presentation/lorem_page.dart';
import '../../name/presentation/name_page.dart';
import '../../password/presentation/password_page.dart';
import '../../phone/presentation/phone_page.dart';
import '../../qr_code/presentation/qr_code_page.dart';
import '../../shared/presentation/alert_footer.dart';
import '../../shared/presentation/responsive.dart';
import '../../timestamp/presentation/timestamp_page.dart';
import '../../uuid/presentation/uuid_page.dart';
import '../../validator/presentation/validator_page.dart';
import '../../video_generator/presentation/video_generator_page.dart';

/// Name shown in the app bar.
const appTitle = 'Fake Generator';

/// Root page that switches between the tools.
///
/// The tools come in sections, the Brazilian documents first. Wide windows
/// list them all in a side panel, under their section titles; medium ones
/// get a [NavigationRail]; phone-sized ones keep the document tools in a
/// [NavigationBar] at the bottom (the reachable spot on a touch device) and
/// the rest behind its "Mais" entry, in a bottom sheet.
///
/// Only the selected page is built; each feature's Bloc lives above [HomePage]
/// (provided in `main.dart`), so generated values survive tab switches.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;

  static const _sections = <_Section>[
    _Section('CPF e CNPJ', [
      _Tool(
        icon: Icons.badge_outlined,
        selectedIcon: Icons.badge,
        label: 'CPF',
        page: CpfPage(),
      ),
      _Tool(
        icon: Icons.business_outlined,
        selectedIcon: Icons.business,
        label: 'CNPJ',
        page: CnpjPage(),
      ),
      _Tool(
        icon: Icons.fact_check_outlined,
        selectedIcon: Icons.fact_check,
        label: 'Validar',
        page: ValidatorPage(),
      ),
    ]),
    _Section('Desenvolvimento', [
      _Tool(
        icon: Icons.fingerprint_outlined,
        selectedIcon: Icons.fingerprint,
        label: 'UUID v4',
        page: UuidPage(),
      ),
      _Tool(
        icon: Icons.schedule_outlined,
        selectedIcon: Icons.schedule,
        label: 'Cron',
        page: CronPage(),
      ),
      _Tool(
        icon: Icons.timer_outlined,
        selectedIcon: Icons.timer,
        label: 'Timestamp',
        page: TimestampPage(),
      ),
    ]),
    _Section('Dados cadastrais', [
      _Tool(
        icon: Icons.person_outline,
        selectedIcon: Icons.person,
        label: 'Nome',
        page: NamePage(),
      ),
      _Tool(
        icon: Icons.email_outlined,
        selectedIcon: Icons.email,
        label: 'E-mail',
        page: EmailPage(),
      ),
      _Tool(
        icon: Icons.phone_outlined,
        selectedIcon: Icons.phone,
        label: 'Telefone',
        page: PhonePage(),
      ),
      _Tool(
        icon: Icons.password_outlined,
        selectedIcon: Icons.password,
        label: 'Senha',
        page: PasswordPage(),
      ),
      _Tool(
        icon: Icons.credit_card_outlined,
        selectedIcon: Icons.credit_card,
        label: 'Cartão',
        page: CreditCardPage(),
      ),
      _Tool(
        icon: Icons.directions_car_outlined,
        selectedIcon: Icons.directions_car,
        label: 'Placa',
        page: LicensePlatePage(),
      ),
    ]),
    _Section('Texto e mídia', [
      _Tool(
        icon: Icons.article_outlined,
        selectedIcon: Icons.article,
        label: 'Lorem',
        page: LoremPage(),
      ),
      _Tool(
        icon: Icons.qr_code_2_outlined,
        selectedIcon: Icons.qr_code_2,
        label: 'QR Code',
        page: QrCodePage(),
      ),
      _Tool(
        icon: Icons.palette_outlined,
        selectedIcon: Icons.palette,
        label: 'Imagem',
        page: ImageGeneratorPage(),
      ),
      _Tool(
        icon: Icons.movie_outlined,
        selectedIcon: Icons.movie,
        label: 'Vídeo',
        page: VideoGeneratorPage(),
      ),
    ]),
  ];

  /// Every tool, in navigation order.
  static final _tools = [for (final section in _sections) ...section.tools];

  /// The tools with their own entry in the phone's bottom bar.
  static final _barTools = _sections.first.tools;

  @override
  Widget build(BuildContext context) {
    final page = _tools[_selectedIndex].page;
    final appBar = AppBar(title: const Text(appTitle));

    if (isCompact(context)) {
      return Scaffold(
        appBar: appBar,
        body: AlertFooter(child: SafeArea(child: page)),
        bottomNavigationBar: _AboveKeyboard(
          child: NavigationBar(
            // Any tool past the bar's own lights up "Mais".
            selectedIndex: min(_selectedIndex, _barTools.length),
            onDestinationSelected: (index) =>
                index < _barTools.length ? _select(index) : _showMore(context),
            destinations: [
              for (final tool in _barTools)
                NavigationDestination(
                  icon: Icon(tool.icon),
                  selectedIcon: Icon(tool.selectedIcon),
                  label: tool.label,
                ),
              const NavigationDestination(
                icon: Icon(Icons.apps_outlined),
                selectedIcon: Icon(Icons.apps),
                label: 'Mais',
              ),
            ],
          ),
        ),
      );
    }

    if (!isExpanded(context)) {
      return Scaffold(
        appBar: appBar,
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: _selectedIndex,
              onDestinationSelected: _select,
              labelType: NavigationRailLabelType.all,
              scrollable: true,
              destinations: [
                for (final tool in _tools)
                  NavigationRailDestination(
                    icon: Icon(tool.icon),
                    selectedIcon: Icon(tool.selectedIcon),
                    label: Text(tool.label),
                  ),
              ],
            ),
            const VerticalDivider(width: 1),
            Expanded(child: AlertFooter(child: page)),
          ],
        ),
      );
    }

    final theme = Theme.of(context);
    return Scaffold(
      appBar: appBar,
      body: Row(
        children: [
          SizedBox(
            width: 232,
            child: LayoutBuilder(
              builder: (context, constraints) => NavigationDrawerTheme(
                data: NavigationDrawerTheme.of(context).copyWith(
                  tileHeight: _tileHeight(
                    constraints.maxHeight,
                    touch: switch (theme.platform) {
                      TargetPlatform.linux ||
                      TargetPlatform.macOS ||
                      TargetPlatform.windows => false,
                      _ => true,
                    },
                  ),
                ),
                // Same color as the page and no elevation: the panel reads
                // as part of the window, set apart only by the divider.
                child: NavigationDrawer(
                  selectedIndex: _selectedIndex,
                  onDestinationSelected: _select,
                  backgroundColor: theme.colorScheme.surface,
                  elevation: 0,
                  children: [
                    for (final section in _sections) ...[
                      _SectionTitle(section.title),
                      for (final tool in section.tools)
                        NavigationDrawerDestination(
                          icon: Icon(tool.icon),
                          selectedIcon: Icon(tool.selectedIcon),
                          label: Text(tool.label),
                        ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          const VerticalDivider(width: 1),
          Expanded(child: AlertFooter(child: page)),
        ],
      ),
    );
  }

  void _select(int index) => setState(() => _selectedIndex = index);

  /// Height of a side panel row: as tall as lets every tool and section
  /// title fit a panel [height] pixels tall without scrolling, up to the
  /// default 56. A 1280×720 window gets 35-pixel rows and 1080p the default;
  /// the least is 32, which is what fits the window Windows opens, whose 720
  /// pixels include the title bar. On a [touch] screen they are never under
  /// the 44 Apple recommends, so a landscape iPad scrolls to the last tools.
  static double _tileHeight(double height, {required bool touch}) =>
      ((height - _sections.length * _SectionTitle.height) / _tools.length)
          .floorToDouble()
          .clamp(touch ? 44 : 32, 56);

  /// Lists the tools that are not in the phone's bottom bar, by section.
  void _showMore(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      // As tall as the list, rather than the default 9/16 of the screen, so
      // every tool shows without scrolling on all but the smallest phones.
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            for (final section in _sections.skip(1)) ...[
              _SectionTitle(section.title),
              for (final tool in section.tools)
                ListTile(
                  // Instead of the default 56, so the list fits a phone.
                  minTileHeight: 48,
                  leading: Icon(tool.icon),
                  title: Text(tool.label),
                  selected: _tools.indexOf(tool) == _selectedIndex,
                  onTap: () {
                    Navigator.pop(context);
                    _select(_tools.indexOf(tool));
                  },
                ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Keeps the phone's bottom bar above the on-screen keyboard.
///
/// A [Scaffold] lays the bar out at the foot of the screen, under the
/// keyboard, which left a page with a focused field no way out. Padding it
/// by the keyboard's height lifts it, and makes the [Scaffold] shrink the
/// body by the bar plus the keyboard. While the keyboard is up the bar's
/// own safe-area padding is zero (it is folded into the keyboard), so it
/// sits right on top of it.
class _AboveKeyboard extends StatelessWidget {
  const _AboveKeyboard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: child,
    );
  }
}

/// A group of tools under a title.
class _Section {
  const _Section(this.title, this.tools);

  final String title;
  final List<_Tool> tools;
}

/// One tool, rendered as a bottom-bar, rail, side-panel or sheet entry.
class _Tool {
  const _Tool({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.page,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final Widget page;
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);

  /// The height it takes in the side panel: the padding plus one line of
  /// `titleSmall`.
  static const height = 26.0;

  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      // Tight ([height] in all) so every tool and title fits the side panel
      // of a 1280×720 window.
      padding: const EdgeInsets.fromLTRB(28, 6, 16, 0),
      // One line, whatever the font: a title that wrapped would push the
      // last tools of the side panel out of a 1280×720 window.
      child: Text(
        title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: theme.textTheme.titleSmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

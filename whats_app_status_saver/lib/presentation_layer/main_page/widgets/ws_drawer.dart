import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../../business_layer/main_page_bloc/main_page_bloc.dart';
import '../../../business_layer/main_page_bloc/main_page_event.dart';
import '../../../core/singleton/ws_app_data.dart';
import '../../../core/widgets/ws_common_dialog.dart';
import '../../../injection/injection_container.dart';
import '../../../resources/images.dart';
import '../../../resources/string_keys.dart';
import '../../../resources/ws_colors.dart';
import '../../../l10n/l10n.dart';

class WSDrawer extends StatefulWidget {
  final MainPageBloc bloc;
  const WSDrawer({
    super.key,
    required this.bloc,
  });

  @override
  State<WSDrawer> createState() => _WSDrawerState();
}

class _WSDrawerState extends State<WSDrawer> {
  String? _version;

  @override
  void initState() {
    super.initState();
    _loadVersion();
  }

  /// Follows the theme actually on screen (System mode may resolve to dark).
  bool get _isDarkMode => Theme.of(context).brightness == Brightness.dark;

  Future<void> _loadVersion() async {
    try {
      final info = await PackageInfo.fromPlatform();
      if (!mounted) return;
      setState(() => _version = '${info.version} (${info.buildNumber})');
    } catch (_) {
      // Version is decorative; leave it out if it can't be read.
    }
  }

  Color get _accent =>
      _isDarkMode ? WSColors.lightGreenColor : WSColors.darkGreenColor;
  Color get _titleColor => _isDarkMode ? Colors.white : Colors.blueGrey[900]!;
  Color get _subtitleColor =>
      _isDarkMode ? Colors.grey[400]! : Colors.blueGrey[400]!;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: _isDarkMode ? WSColors.surfaceDark : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(right: Radius.circular(28)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              children: [
                _buildSectionLabel(context.l10n.preferencesSection),
                _buildThemeSelector(),
                const SizedBox(height: 8),
                _buildSectionLabel(context.l10n.generalSection),
                _buildItem(
                  icon: Icons.lightbulb_outline_rounded,
                  title: context.l10n.howToUse,
                  subtitle: context.l10n.howToUseSubtitle,
                  onTap: _onHowToUseTap,
                ),
                _buildItem(
                  icon: Icons.share_rounded,
                  title: context.l10n.shareApp,
                  subtitle: context.l10n.shareAppSubtitle,
                  onTap: _onShareAppTap,
                ),
              ],
            ),
          ),
          _buildFooter(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: _isDarkMode
              ? [Colors.grey[850]!, Colors.grey[900]!]
              : const [WSColors.darkGreenColor, WSColors.deepGreenColor],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 76,
                height: 76,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.2),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Image.asset(Images.wsSaverDrawerImg),
              ),
              const SizedBox(height: 16),
              const Text(
                StringKeys.wsAppTitle,
                style: TextStyle(
                  fontFamily: 'Montserrat',
                  fontWeight: FontWeight.w700,
                  fontSize: 22,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                context.l10n.appSubtitle,
                style: const TextStyle(
                  fontFamily: 'Montserrat',
                  fontSize: 13,
                  color: Colors.white70,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionLabel(String text) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 16, 12, 8),
      child: Text(
        text.toUpperCase(),
        style: TextStyle(
          fontFamily: 'Montserrat',
          fontWeight: FontWeight.w700,
          fontSize: 12,
          letterSpacing: 1.2,
          color: _subtitleColor,
        ),
      ),
    );
  }

  Widget _buildItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Widget? trailing,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: ListTile(
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: _accent.withValues(alpha: _isDarkMode ? 0.18 : 0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: _accent),
        ),
        title: Text(
          title,
          style: TextStyle(
            fontFamily: 'Montserrat',
            fontWeight: FontWeight.w600,
            fontSize: 16,
            color: _titleColor,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(
            fontFamily: 'Montserrat',
            fontSize: 12.5,
            color: _subtitleColor,
          ),
        ),
        trailing: trailing ??
            Icon(Icons.chevron_right_rounded, color: _subtitleColor),
      ),
    );
  }

  Widget _buildFooter() {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
        child: Column(
          children: [
            Divider(
              color: _isDarkMode ? Colors.white12 : Colors.black12,
              height: 24,
            ),
            if (_version != null)
              Text(
                context.l10n.version(_version!),
                style: TextStyle(
                  fontFamily: 'Montserrat',
                  fontSize: 12,
                  color: _subtitleColor,
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _onHowToUseTap() {
    showDialog(
      context: context,
      builder: (_) => WSCommonDialog(
        bodyColor:
            _isDarkMode ? const Color.fromARGB(255, 54, 53, 53) : Colors.white,
        headingColor: _isDarkMode ? Colors.white : Colors.black,
        headingText: context.l10n.howToUse,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildStep(1, context.l10n.howToUseStep1),
            _buildStep(2, context.l10n.howToUseStep2),
            _buildStep(3, context.l10n.howToUseStep3),
          ],
        ),
      ),
    );
  }

  Widget _buildStep(int number, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: _accent, shape: BoxShape.circle),
            child: Text(
              '$number',
              style: const TextStyle(
                fontFamily: 'Montserrat',
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontFamily: 'Montserrat',
                fontWeight: FontWeight.w600,
                fontSize: 16,
                color: _isDarkMode ? Colors.white : Colors.blueGrey[900],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _onShareAppTap() {
    final l10n = context.l10n;
    widget.bloc.add(ShareWsAPPEvent(
      text: '${l10n.shareAppMessage}\n${StringKeys.shareAppUrl}',
      subject: l10n.shareAppSubject,
    ));
  }

  /// One choice in the theme selector: icon above a single-line label, so
  /// longer translations fit without wrapping.
  Widget _themeOption(
      ThemeMode mode, IconData icon, String label, ThemeMode current) {
    final selected = mode == current;
    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        label: label,
        excludeSemantics: true,
        child: Material(
          color: selected
              ? _accent.withValues(alpha: _isDarkMode ? 0.22 : 0.12)
              : Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(
              color: selected
                  ? _accent
                  : (_isDarkMode ? Colors.white24 : Colors.black12),
              width: selected ? 1.5 : 1,
            ),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: selected
                ? null
                : () => widget.bloc.add(ChangeThemeModeEvent(mode)),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
              child: Column(
                children: [
                  Icon(icon,
                      size: 22, color: selected ? _accent : _subtitleColor),
                  const SizedBox(height: 6),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      label,
                      maxLines: 1,
                      style: TextStyle(
                        fontFamily: 'Montserrat',
                        fontWeight:
                            selected ? FontWeight.w700 : FontWeight.w500,
                        fontSize: 13,
                        color: selected ? _accent : _subtitleColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// System / Light / Dark choice.
  Widget _buildThemeSelector() {
    final l10n = context.l10n;
    final current = di<WsAppData>().themeMode;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: _accent.withValues(alpha: _isDarkMode ? 0.18 : 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.palette_outlined, color: _accent),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.theme,
                      style: TextStyle(
                        fontFamily: 'Montserrat',
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                        color: _titleColor,
                      ),
                    ),
                    Text(
                      l10n.themeSubtitle,
                      style: TextStyle(
                        fontFamily: 'Montserrat',
                        fontSize: 12.5,
                        color: _subtitleColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _themeOption(ThemeMode.system, Icons.brightness_auto_rounded,
                  l10n.themeSystem, current),
              const SizedBox(width: 8),
              _themeOption(ThemeMode.light, Icons.light_mode_rounded,
                  l10n.themeLight, current),
              const SizedBox(width: 8),
              _themeOption(ThemeMode.dark, Icons.dark_mode_rounded,
                  l10n.themeDark, current),
            ],
          ),
        ],
      ),
    );
  }
}

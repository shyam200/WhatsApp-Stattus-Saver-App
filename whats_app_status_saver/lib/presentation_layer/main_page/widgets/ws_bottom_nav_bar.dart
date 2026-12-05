import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../resources/ws_colors.dart';

/// A tab shown in [WSBottomNavBar].
class WSNavItem {
  final IconData icon;
  final IconData selectedIcon;
  final String label;

  /// Optional count shown as a small badge (e.g. number of statuses).
  final int? count;

  const WSNavItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    this.count,
  });
}

/// Floating, rounded bottom navigation bar.
///
/// The selected tab expands into a tinted pill with a filled icon and label;
/// unselected tabs show a muted outline icon. Adapts to light and dark theme.
class WSBottomNavBar extends StatelessWidget {
  final List<WSNavItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  const WSBottomNavBar({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Container(
        height: 68,
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: isDark ? Colors.grey[850] : Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isDark
                ? Colors.white.withValues(alpha: 0.06)
                : Colors.black.withValues(alpha: 0.04),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.4 : 0.10),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          children: [
            for (var i = 0; i < items.length; i++)
              Expanded(
                child: _NavTab(
                  item: items[i],
                  selected: i == currentIndex,
                  isDark: isDark,
                  onTap: () {
                    if (i == currentIndex) return;
                    HapticFeedback.selectionClick();
                    onTap(i);
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _NavTab extends StatelessWidget {
  final WSNavItem item;
  final bool selected;
  final bool isDark;
  final VoidCallback onTap;

  const _NavTab({
    required this.item,
    required this.selected,
    required this.isDark,
    required this.onTap,
  });

  static const _duration = Duration(milliseconds: 250);

  @override
  Widget build(BuildContext context) {
    final accent = isDark ? WSColors.lightGreenColor : WSColors.darkGreenColor;
    final muted = isDark ? Colors.grey[500]! : Colors.blueGrey[300]!;
    final foreground = selected ? accent : muted;

    return Semantics(
      button: true,
      selected: selected,
      label: item.count == null ? item.label : '${item.label}, ${item.count}',
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Center(
          child: AnimatedContainer(
            duration: _duration,
            curve: Curves.easeOutCubic,
            padding: EdgeInsets.symmetric(
              horizontal: selected ? 16 : 12,
              vertical: 8,
            ),
            decoration: BoxDecoration(
              color: selected
                  ? accent.withValues(alpha: isDark ? 0.18 : 0.12)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(18),
            ),
            // Scales down instead of overflowing on very narrow screens.
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _iconWithBadge(foreground, accent, muted),
                  // Label slides in only for the selected tab.
                  AnimatedSize(
                    duration: _duration,
                    curve: Curves.easeOutCubic,
                    child: selected
                        ? Padding(
                            padding: const EdgeInsets.only(left: 8),
                            child: Text(
                              item.label,
                              maxLines: 1,
                              style: TextStyle(
                                fontFamily: 'Montserrat',
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                                color: accent,
                              ),
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Icon with the count badge pinned to its top-right corner.
  Widget _iconWithBadge(Color foreground, Color accent, Color muted) {
    final icon = AnimatedSwitcher(
      duration: _duration,
      transitionBuilder: (child, animation) =>
          ScaleTransition(scale: animation, child: child),
      child: Icon(
        selected ? item.selectedIcon : item.icon,
        key: ValueKey(selected),
        color: foreground,
        size: 26,
      ),
    );
    final count = item.count;
    if (count == null || count <= 0) return icon;
    return Padding(
      // Room for the badge so it isn't clipped by the pill.
      padding: const EdgeInsets.only(top: 4, right: 10),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          icon,
          Positioned(
            top: -8,
            right: -14,
            child: _CountBadge(
              count: count,
              selected: selected,
              accent: accent,
              muted: muted,
            ),
          ),
        ],
      ),
    );
  }
}

class _CountBadge extends StatelessWidget {
  final int count;
  final bool selected;
  final Color accent;
  final Color muted;

  const _CountBadge({
    required this.count,
    required this.selected,
    required this.accent,
    required this.muted,
  });

  @override
  Widget build(BuildContext context) {
    // Ring matches what's behind the badge (bar, or the tinted pill when
    // selected) so the badge looks cut out of it.
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final barColor = isDark ? Colors.grey[850]! : Colors.white;
    final ring = selected
        ? Color.alphaBlend(
            accent.withValues(alpha: isDark ? 0.18 : 0.12), barColor)
        : barColor;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      constraints: const BoxConstraints(minWidth: 20),
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
      decoration: BoxDecoration(
        color: selected ? accent : muted,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: ring, width: 2),
      ),
      child: Text(
        count > 99 ? '99+' : '$count',
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontFamily: 'Montserrat',
          fontWeight: FontWeight.w700,
          fontSize: 11,
          color: Colors.white,
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../../resources/ws_colors.dart';

/// Centered illustration-style message: tinted icon, title, description and
/// an optional action (e.g. a [WSEmptyStateButton]).
class WSEmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final Widget? action;

  /// Enables pull-to-refresh when set.
  final RefreshCallback? onRefresh;

  const WSEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.action,
    this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = isDark ? WSColors.lightGreenColor : WSColors.darkGreenColor;

    final content = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: isDark ? 0.18 : 0.10),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 44, color: accent),
          ),
          const SizedBox(height: 24),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Montserrat',
              fontWeight: FontWeight.w700,
              fontSize: 19,
              color: isDark ? Colors.white : Colors.blueGrey[900],
            ),
          ),
          const SizedBox(height: 10),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Montserrat',
              fontSize: 14,
              height: 1.45,
              color: isDark ? Colors.grey[400] : Colors.blueGrey[500],
            ),
          ),
          if (action != null) ...[
            const SizedBox(height: 28),
            action!,
          ],
        ],
      ),
    );

    // Fill the viewport and stay scrollable so pull-to-refresh works even
    // though the content is shorter than the screen.
    return LayoutBuilder(builder: (context, constraints) {
      final scrollable = SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Center(child: content),
        ),
      );
      final refresh = onRefresh;
      if (refresh == null) return scrollable;
      return RefreshIndicator(
        onRefresh: refresh,
        color: WSColors.darkGreenColor,
        child: scrollable,
      );
    });
  }
}

/// Full-width primary button used as an empty-state action.
class WSEmptyStateButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  const WSEmptyStateButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: FilledButton.icon(
        style: FilledButton.styleFrom(
          backgroundColor:
              isDark ? WSColors.lightGreenColor : WSColors.darkGreenColor,
          foregroundColor: Colors.white,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(
            fontFamily: 'Montserrat',
            fontWeight: FontWeight.w700,
            fontSize: 16,
          ),
        ),
        onPressed: onPressed,
        icon: Icon(icon),
        label: Text(label),
      ),
    );
  }
}

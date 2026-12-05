import 'dart:io';

import 'package:flutter/material.dart';

import '../../resources/ws_colors.dart';
import 'status_detail_route.dart';
import '../../l10n/l10n.dart';

const double _spacing = 10;
const double _horizontalPadding = 16;
const double _tileAspectRatio = 3 / 4; // statuses are portrait

/// 3 columns on phones, more on tablets / landscape.
int _columnsFor(double width) => (width / 105).floor().clamp(2, 6);

/// Grid of status tiles with a "Recent statuses" header.
///
/// [files] are the images to show: the status images themselves, or the
/// generated thumbnails for videos. [saved] and [durations], when given, are
/// index-aligned with [files].
class StatusGrid extends StatelessWidget {
  final List<File> files;
  final bool isVideo;
  final ValueChanged<int> onTap;
  final List<bool>? saved;
  final List<Duration?>? durations;

  /// Enables pull-to-refresh when set.
  final RefreshCallback? onRefresh;

  const StatusGrid({
    super.key,
    required this.files,
    required this.onTap,
    this.isVideo = false,
    this.saved,
    this.durations,
    this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return LayoutBuilder(builder: (context, constraints) {
      final width = constraints.maxWidth - _horizontalPadding * 2;
      final columns = _columnsFor(width);
      final tileWidth = (width - _spacing * (columns - 1)) / columns;

      final scrollView = CustomScrollView(
        // Always scrollable so pull-to-refresh works with only a few tiles.
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
                _horizontalPadding, 20, _horizontalPadding, 14),
            sliver: SliverToBoxAdapter(
              child: _GridHeader(count: files.length, isDark: isDark),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
                _horizontalPadding, 0, _horizontalPadding, 24),
            sliver: SliverGrid(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columns,
                mainAxisSpacing: _spacing,
                crossAxisSpacing: _spacing,
                childAspectRatio: _tileAspectRatio,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, index) => _StatusTile(
                  file: files[index],
                  isVideo: isVideo,
                  isDark: isDark,
                  isSaved: _at<bool>(saved, index) ?? false,
                  duration: _at<Duration?>(durations, index),
                  // Decode at display size instead of full resolution.
                  cacheWidth:
                      (tileWidth * MediaQuery.devicePixelRatioOf(context))
                          .round(),
                  onTap: () => onTap(index),
                ),
                childCount: files.length,
              ),
            ),
          ),
        ],
      );

      final refresh = onRefresh;
      if (refresh == null) return scrollView;
      return RefreshIndicator(
        onRefresh: refresh,
        color: WSColors.darkGreenColor,
        child: scrollView,
      );
    });
  }

  static T? _at<T>(List<T>? list, int index) =>
      list != null && index < list.length ? list[index] : null;
}

/// Placeholder grid with a shimmer, shown while statuses or thumbnails load.
class StatusGridSkeleton extends StatelessWidget {
  final int tileCount;

  const StatusGridSkeleton({super.key, this.tileCount = 9});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final base = isDark ? WSColors.surfaceDark : Colors.grey[300]!;

    Widget block({double? width, double? height, double radius = 8}) =>
        Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            color: base,
            borderRadius: BorderRadius.circular(radius),
          ),
        );

    return _Shimmer(
      isDark: isDark,
      child: LayoutBuilder(builder: (context, constraints) {
        final width = constraints.maxWidth - _horizontalPadding * 2;
        return ListView(
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(
              _horizontalPadding, 20, _horizontalPadding, 24),
          children: [
            block(width: 170, height: 20),
            const SizedBox(height: 10),
            block(width: 230, height: 13),
            const SizedBox(height: 16),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: _columnsFor(width),
              mainAxisSpacing: _spacing,
              crossAxisSpacing: _spacing,
              childAspectRatio: _tileAspectRatio,
              children: [
                for (var i = 0; i < tileCount; i++) block(radius: 14),
              ],
            ),
          ],
        );
      }),
    );
  }
}

/// Sweeps a soft highlight across [child]. Static when the OS asks for
/// reduced motion.
class _Shimmer extends StatefulWidget {
  final Widget child;
  final bool isDark;

  const _Shimmer({required this.child, required this.isDark});

  @override
  State<_Shimmer> createState() => _ShimmerState();
}

class _ShimmerState extends State<_Shimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1300),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return widget.child;
    final highlight = widget.isDark
        ? Colors.white.withValues(alpha: 0.08)
        : Colors.white.withValues(alpha: 0.7);

    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) {
        final t = _controller.value * 3 - 1; // sweep from -1 to 2
        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (bounds) => LinearGradient(
            begin: Alignment(t - 1, -0.3),
            end: Alignment(t, 0.3),
            colors: [Colors.transparent, highlight, Colors.transparent],
          ).createShader(bounds),
          child: child,
        );
      },
    );
  }
}

class _GridHeader extends StatelessWidget {
  final int count;
  final bool isDark;

  const _GridHeader({required this.count, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final accent = isDark ? WSColors.lightGreenColor : WSColors.darkGreenColor;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              context.l10n.recentStatuses,
              style: TextStyle(
                fontFamily: 'Montserrat',
                fontWeight: FontWeight.w700,
                fontSize: 18,
                color: isDark ? Colors.white : Colors.blueGrey[900],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: accent.withValues(alpha: isDark ? 0.2 : 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '$count',
                style: TextStyle(
                  fontFamily: 'Montserrat',
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                  color: accent,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          context.l10n.statusGridHint,
          style: TextStyle(
            fontFamily: 'Montserrat',
            fontSize: 13,
            color: isDark ? Colors.grey[400] : Colors.blueGrey[400],
          ),
        ),
      ],
    );
  }
}

class _StatusTile extends StatelessWidget {
  final File file;
  final bool isVideo;
  final bool isDark;
  final bool isSaved;
  final Duration? duration;
  final int cacheWidth;
  final VoidCallback onTap;

  const _StatusTile({
    required this.file,
    required this.isVideo,
    required this.isDark,
    required this.isSaved,
    required this.duration,
    required this.cacheWidth,
    required this.onTap,
  });

  static const _radius = BorderRadius.all(Radius.circular(14));

  @override
  Widget build(BuildContext context) {
    final placeholderColor = isDark ? WSColors.surfaceDark : Colors.grey[200]!;
    final d = duration;

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: _radius,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: _radius,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ColoredBox(color: placeholderColor),
            // Video thumbnails that failed to generate are empty paths.
            if (file.path.isEmpty)
              _placeholderIcon()
            else
              // Expands into the full-screen viewer when the tile is opened.
              Hero(
                tag: statusHeroTag(file),
                child: Image.file(
                  file,
                  fit: BoxFit.cover,
                  cacheWidth: cacheWidth,
                  errorBuilder: (_, __, ___) => _placeholderIcon(),
                  frameBuilder: (_, child, frame, wasSyncLoaded) {
                    if (wasSyncLoaded) return child;
                    return AnimatedOpacity(
                      opacity: frame == null ? 0 : 1,
                      duration: const Duration(milliseconds: 250),
                      child: child,
                    );
                  },
                ),
              ),
            if (isVideo) ...[
              // Bottom fade so the play icon and duration read on bright frames.
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Colors.black54],
                    stops: [0.5, 1],
                  ),
                ),
              ),
              Center(
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.35),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white70, width: 1.5),
                  ),
                  child: const Icon(Icons.play_arrow_rounded,
                      color: Colors.white, size: 26),
                ),
              ),
              if (d != null)
                Positioned(
                  right: 8,
                  bottom: 8,
                  child: Text(
                    _formatDuration(d),
                    style: const TextStyle(
                      fontFamily: 'Montserrat',
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                      color: Colors.white,
                      shadows: [Shadow(color: Colors.black54, blurRadius: 4)],
                    ),
                  ),
                ),
            ],
            if (isSaved)
              const Positioned(top: 8, right: 8, child: _SavedBadge()),
            Material(
              type: MaterialType.transparency,
              child: InkWell(onTap: onTap),
            ),
          ],
        ),
      ),
    );
  }

  Widget _placeholderIcon() {
    return Center(
      child: Icon(
        isVideo ? Icons.videocam_outlined : Icons.image_outlined,
        color: isDark ? Colors.grey[600] : Colors.blueGrey[200],
        size: 32,
      ),
    );
  }

  static String _formatDuration(Duration d) {
    final minutes = d.inMinutes;
    final seconds = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }
}

/// Small green check shown on statuses the user has already saved.
class _SavedBadge extends StatelessWidget {
  const _SavedBadge();

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: context.l10n.saved,
      child: Container(
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: WSColors.darkGreenColor,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 2),
          boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 4)],
        ),
        child: const Icon(Icons.check_rounded, size: 14, color: Colors.white),
      ),
    );
  }
}

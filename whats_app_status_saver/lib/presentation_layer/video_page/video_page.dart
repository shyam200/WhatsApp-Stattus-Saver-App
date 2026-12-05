import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../business_layer/video_page_bloc/video_page_bloc.dart';
import '../../business_layer/video_page_bloc/video_page_event.dart';
import '../../business_layer/video_page_bloc/video_page_state.dart';
import '../../core/local_storage/saved_status_store.dart';
import '../../core/widgets/ws_common_dialog.dart';
import '../../injection/injection_container.dart';
import '../../resources/text_styles.dart';
import '../widgets/open_whatsapp.dart';
import '../widgets/status_detail_route.dart';
import '../widgets/status_grid.dart';
import '../widgets/ws_empty_state.dart';
import 'video_detail_page.dart';
import '../../l10n/l10n.dart';

class Videopage extends StatefulWidget {
  final List<File> filesList;

  /// Pull-to-refresh handler; reloads statuses from WhatsApp.
  final RefreshCallback? onRefresh;

  const Videopage({super.key, required this.filesList, this.onRefresh});

  @override
  State<Videopage> createState() => _VideopageState();
}

class _VideopageState extends State<Videopage> {
  late VideoPageBloc _videoPageBloc;
  final SavedStatusStore _savedStore = di<SavedStatusStore>();

  // Index-aligned with widget.filesList once _loaded is true.
  List<File> _thumbnails = [];
  List<Duration?> _durations = [];
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _videoPageBloc = di<VideoPageBloc>();
    _loadThumbnails();
  }

  @override
  void didUpdateWidget(covariant Videopage oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Statuses were refreshed: regenerate thumbnails so tiles stay aligned
    // with the new video list (cached ones are reused, so this is quick).
    final oldPaths = [for (final f in oldWidget.filesList) f.path];
    final newPaths = [for (final f in widget.filesList) f.path];
    if (!listEquals(oldPaths, newPaths)) _loadThumbnails();
  }

  void _loadThumbnails() {
    _loaded = false;
    _videoPageBloc.add(GenerateVideosThumbnailEvent(widget.filesList));
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer(
      bloc: _videoPageBloc,
      listener: (context, state) {
        if (state is VideosThumbnailLoadedState) {
          _thumbnails = state.videosThumbnail;
          _durations = state.durations;
          _loaded = true;
        } else if (state is TechnicalErrorState) {
          showDialog(
              context: context,
              builder: (_) => WSCommonDialog(
                    crossIcnColor: Colors.black,
                    headingText: context.l10n.techErrorTitle,
                    body: Text(context.l10n.techErrorText,
                        style: TextStyles.bodyText),
                  ));
        }
      },
      builder: (context, state) {
        return Scaffold(
          // The main page paints the background.
          backgroundColor: Colors.transparent,
          body: _buildBody(),
        );
      },
    );
  }

  Widget _buildBody() {
    if (widget.filesList.isNotEmpty && !_loaded) {
      return StatusGridSkeleton(
          tileCount: widget.filesList.length.clamp(3, 12));
    }
    if (widget.filesList.isEmpty || _thumbnails.isEmpty) {
      return WSEmptyState(
        icon: Icons.videocam_outlined,
        title: context.l10n.noVideosTitle,
        message: context.l10n.noStatusesText,
        onRefresh: widget.onRefresh,
        action: WSEmptyStateButton(
          icon: Icons.open_in_new_rounded,
          label: context.l10n.openWhatsApp,
          onPressed: () => openWhatsAppOrNotify(context),
        ),
      );
    }
    // Rebuilds when a status is saved, so its tick appears straight away.
    return ValueListenableBuilder<Set<String>>(
      valueListenable: _savedStore.saved,
      builder: (context, _, __) => StatusGrid(
        files: _thumbnails,
        isVideo: true,
        durations: _durations,
        saved: [
          for (final f in widget.filesList) _savedStore.isSaved(f.path),
        ],
        onTap: _navigateVideoDetailView,
        onRefresh: widget.onRefresh,
      ),
    );
  }

  void _navigateVideoDetailView(int index) {
    Navigator.of(context).push(statusDetailRoute(VideoDetailPage(
      bloc: _videoPageBloc,
      video: widget.filesList[index],
      thumbnail: index < _thumbnails.length ? _thumbnails[index] : null,
    )));
  }
}

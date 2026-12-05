import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:video_player/video_player.dart';

import '../../business_layer/video_page_bloc/video_page_bloc.dart';
import '../../business_layer/video_page_bloc/video_page_event.dart';
import '../../business_layer/video_page_bloc/video_page_state.dart';
import '../../core/local_storage/saved_status_store.dart';
import '../../injection/injection_container.dart';
import '../../resources/ws_colors.dart';
import '../widgets/detail_view_chrome.dart';
import '../widgets/status_detail_route.dart';
import 'ws_video_player.dart';
import '../../l10n/l10n.dart';

/// Full-screen player for a status video.
class VideoDetailPage extends StatefulWidget {
  final File video;

  /// Grid thumbnail for [video]; shown (and used as the Hero) until the
  /// video is ready to play.
  final File? thumbnail;
  final VideoPageBloc bloc;

  const VideoDetailPage({
    super.key,
    required this.video,
    required this.bloc,
    this.thumbnail,
  });

  @override
  State<VideoDetailPage> createState() => _VideoDetailPageState();
}

class _VideoDetailPageState extends State<VideoDetailPage> {
  late VideoPlayerController _videoPlayerController;
  bool _isReady = false;

  @override
  void initState() {
    super.initState();
    _videoPlayerController = VideoPlayerController.file(widget.video)
      ..initialize().then((_) {
        if (!mounted) return;
        setState(() => _isReady = true);
      });
  }

  @override
  void dispose() {
    _videoPlayerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener(
      bloc: widget.bloc,
      listener: (context, state) {
        if (state is GalleryVideoDownloadedSuccessState) {
          showSavedSnackBar(context, context.l10n.videoSaved);
        }
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Column(
          children: [
            const DetailTopBar(),
            Expanded(child: _buildPlayerArea()),
            ValueListenableBuilder<Set<String>>(
              valueListenable: di<SavedStatusStore>().saved,
              builder: (context, _, __) => DetailActionBar(
                isSaved: di<SavedStatusStore>().isSaved(widget.video.path),
                onSave: _onDownloadTap,
                onShare: _onShareTap,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlayerArea() {
    final thumbnail = widget.thumbnail;
    final hasThumbnail = thumbnail != null && thumbnail.path.isNotEmpty;

    return Stack(
      fit: StackFit.expand,
      children: [
        // Thumbnail stays underneath so there's no flash of black while the
        // video initialises; it's also where the grid tile's Hero lands.
        if (hasThumbnail)
          Center(
            child: Hero(
              tag: statusHeroTag(thumbnail),
              child: Image.file(thumbnail, fit: BoxFit.contain),
            ),
          ),
        AnimatedOpacity(
          opacity: _isReady ? 1 : 0,
          duration: const Duration(milliseconds: 300),
          child: _isReady
              ? ColoredBox(
                  color: Colors.black,
                  child: WsVideoPlayer(
                      videoPlayerController: _videoPlayerController),
                )
              : const SizedBox.shrink(),
        ),
        if (!_isReady)
          const Center(
            child: CircularProgressIndicator(color: WSColors.lightGreenColor),
          ),
      ],
    );
  }

  void _onDownloadTap() {
    widget.bloc.add(GetStatusVideoDownloadEvent(url: widget.video.path));
  }

  void _onShareTap() {
    widget.bloc.add(StatusVideoShareEvent(widget.video));
  }
}

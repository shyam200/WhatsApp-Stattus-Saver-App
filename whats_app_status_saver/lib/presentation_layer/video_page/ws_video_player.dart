import 'package:chewie/chewie.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../../resources/ws_colors.dart';

class WsVideoPlayer extends StatefulWidget {
  const WsVideoPlayer({
    super.key,
    required VideoPlayerController videoPlayerController,
  }) : _videoPlayerController = videoPlayerController;

  final VideoPlayerController _videoPlayerController;

  @override
  State<WsVideoPlayer> createState() => _WsVideoPlayerState();
}

class _WsVideoPlayerState extends State<WsVideoPlayer> {
  late ChewieController _chewieController;
  @override
  void initState() {
    super.initState();

    final controller = widget._videoPlayerController;
    _chewieController = ChewieController(
      videoPlayerController: controller,
      looping: true,
      autoPlay: true,
      // Use the video's real shape instead of a fixed ratio, which stretched
      // anything that wasn't exactly 1:2.
      aspectRatio:
          controller.value.isInitialized ? controller.value.aspectRatio : null,
      materialProgressColors: ChewieProgressColors(
        playedColor: WSColors.lightGreenColor,
        handleColor: WSColors.lightGreenColor,
        bufferedColor: Colors.white38,
        backgroundColor: Colors.white24,
      ),
    );
  }

  @override
  void dispose() {
    _chewieController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Chewie(
      controller: _chewieController,
    );
  }
}

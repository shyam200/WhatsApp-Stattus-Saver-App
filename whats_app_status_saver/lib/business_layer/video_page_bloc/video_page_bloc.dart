import 'dart:async';
import 'dart:developer';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gal/gal.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/local_storage/saved_status_store.dart';
import '../../core/local_storage/thumbnail_cache.dart';
import '../../core/method_channels/ws_platform_channel.dart';
import 'video_page_event.dart';
import 'video_page_state.dart';

class VideoPageBloc extends Bloc<VideoPageEvent, VideoPageState> {
  final ThumbnailCache thumbnailCache;
  final WSPlatformChannel platformChannel;
  final SavedStatusStore savedStatusStore;

  VideoPageBloc({
    required this.thumbnailCache,
    required this.platformChannel,
    required this.savedStatusStore,
  }) : super(VideoPageInitialState()) {
    on<GetStatusVideoDownloadEvent>(_downloadStatusVideoOnGallery);
    on<StatusVideoShareEvent>(_shareStatusVideoOnSocial);
    on<GenerateVideosThumbnailEvent>(_generateVideosThumbnail);
    on<StatusVideoInitialiseEvent>((event, emit) async {
      emit(VideoPageLoadingState());
      await Future.delayed(const Duration(milliseconds: 200));
      emit(VideoDetailInitialisedtState());
    });
  }

  //Method to save videos to gallery in android and photos on IOS
  FutureOr<void> _downloadStatusVideoOnGallery(
      GetStatusVideoDownloadEvent event, Emitter<VideoPageState> emit) async {
    try {
      emit(VideoPageLoadingState());

      await Gal.putVideo(event.url);
      await savedStatusStore.markSaved(event.url);
      emit(const GalleryVideoDownloadedSuccessState());
    } catch (exception, stackTrace) {
      log('exception:- $exception \nstackTrace:- $stackTrace');
    }
  }

//Share video on any social media platfrom present on device
  FutureOr<void> _shareStatusVideoOnSocial(
      StatusVideoShareEvent event, Emitter<VideoPageState> emit) {
    try {
      final file = event.videoFile;
      SharePlus.instance
          .share(ShareParams(files: [XFile(file.path)], subject: 'Ws Share'));
    } catch (exception, stackTrace) {
      log('exception:- $exception \nstackTrace:- $stackTrace');
    }
  }

//Generate thumbnails for the given video files, reusing cached ones where possible.
  //The returned list is index-aligned with event.videoFiles.
  FutureOr<void> _generateVideosThumbnail(
      GenerateVideosThumbnailEvent event, Emitter<VideoPageState> emit) async {
    try {
      emit(VideoPageLoadingState());
      // Thumbnails and durations are independent, so fetch them together.
      final thumbnailsFuture = thumbnailCache.thumbnailsFor(event.videoFiles);
      final durationsFuture = platformChannel
          .getVideoDurations([for (final f in event.videoFiles) f.path]);
      final thumbnails = await thumbnailsFuture;
      final durations = await durationsFuture;
      emit(VideosThumbnailLoadedState(thumbnails, durations));
    } catch (exception, stackTrace) {
      log('exception:- $exception \nstackTrace:- $stackTrace');
      //if anything goes wrong, start from a clean cache next time
      await thumbnailCache.clear();
      emit(TechnicalErrorState());
    }
  }
}

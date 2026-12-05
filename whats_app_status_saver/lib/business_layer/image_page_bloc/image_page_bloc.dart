import 'dart:async';
import 'dart:developer';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gal/gal.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/local_storage/saved_status_store.dart';
import 'image_page_event.dart';
import 'image_page_state.dart';

class ImagePageBloc extends Bloc<ImagePageEvent, ImagePageState> {
  final SavedStatusStore savedStatusStore;

  ImagePageBloc({required this.savedStatusStore})
      : super(ImagePageInitialState()) {
    on<StatusImageDownloadEvent>(_downloadStatusImageOnGallery);
    on<StatusImageShareEvent>(_shareStatusImageOnSocial);
  }

//Method to save images to gallery in android and photos on IOS
  FutureOr<void> _downloadStatusImageOnGallery(
      StatusImageDownloadEvent event, Emitter<ImagePageState> emit) async {
    try {
      emit(ImagePageLoadingState());

      await Gal.putImage(event.url);
      await savedStatusStore.markSaved(event.url);
      emit(const GalleryImageDownloadedSuccessState());
    } catch (exception, stackTrace) {
      log('exception:- $exception \nstackTrace:- $stackTrace');
    }
  }

  FutureOr<void> _shareStatusImageOnSocial(
      StatusImageShareEvent event, Emitter<ImagePageState> emit) {
    try {
      final file = event.imageFile;
      SharePlus.instance
          .share(ShareParams(files: [XFile(file.path)], subject: 'Ws Share'));
    } catch (exception, stackTrace) {
      log('exception:- $exception \nstackTrace:- $stackTrace');
    }
  }
}

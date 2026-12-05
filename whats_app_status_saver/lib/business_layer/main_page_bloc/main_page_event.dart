import 'package:flutter/material.dart';
import 'dart:io';

import 'package:equatable/equatable.dart';

abstract class MainPageEvent extends Equatable {
  const MainPageEvent();
  @override
  List<Object?> get props => [];
}

class MainPageLoadingEvent extends MainPageEvent {}

class GetGalleryPermissionEvent extends MainPageEvent {}

class GetWsFilesEvent extends MainPageEvent {}

class GetPermissionDialogEvent extends MainPageEvent {}

class CheckGalleryPermissionStatusEvent extends MainPageEvent {
  final bool isResumeState;

  const CheckGalleryPermissionStatusEvent({this.isResumeState = false});
  @override
  List<Object?> get props => [isResumeState];
}

// class GetStatusDownloadEvent extends MainPageEvent {
//   final String url;
//   final bool isVideoDetailView;

//   const GetStatusDownloadEvent(
//       {required this.url, required this.isVideoDetailView});

//   @override
//   List<Object?> get props => [url, isVideoDetailView];
// }

class GetStatusWishlistEvent extends MainPageEvent {}

class GetStatusShareEvent extends MainPageEvent {}

class GetWhatsAppStatusesEvent extends MainPageEvent {
  // final Saf dirPath;
  final List<File> imageList;
  // final bool isGranted;

  const GetWhatsAppStatusesEvent(this.imageList);
  @override
  List<Object?> get props => [imageList];
}

class ChangeThemeModeEvent extends MainPageEvent {
  final ThemeMode themeMode;

  const ChangeThemeModeEvent(this.themeMode);
  @override
  List<Object?> get props => [themeMode];
}

class ShareWsAPPEvent extends MainPageEvent {
  /// Localized share message and subject, built by the UI.
  final String text;
  final String subject;

  const ShareWsAPPEvent({required this.text, required this.subject});
  @override
  List<Object?> get props => [text, subject];
}

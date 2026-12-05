import 'package:flutter/material.dart';
import 'dart:io';

import 'package:equatable/equatable.dart';

abstract class MainPageState extends Equatable {
  const MainPageState();
  @override
  List<Object?> get props => [];
}

class MainPageInitialState extends MainPageState {}

class MainPageLoadingState extends MainPageState {}

class MainPageDataLoadedState extends MainPageState {}

class GalleryPermissionGrantedState extends MainPageState {
  // final Saf dirPath;
  final List<File> imageList;

  const GalleryPermissionGrantedState(this.imageList);
  @override
  List<Object?> get props => [imageList];
}

class GalleryPermissionDialogState extends MainPageState {}

class GalleryPermissionAllowedState extends MainPageState {}

class GalleryPermissionNotAllowedState extends MainPageState {
  final bool isResumeState;
  final bool isAndroidBelow10;

  const GalleryPermissionNotAllowedState(
      {this.isResumeState = false, this.isAndroidBelow10 = false});
  @override
  List<Object?> get props => [isResumeState, isAndroidBelow10];
}

class TechnicalErrorState extends MainPageState {}

// class GalleryPermissionTemporarilyDeniedState extends MainPageState {}

// class GalleryPermissionPermanentlyDeniedState extends MainPageState {}

class GalleryFilesLoadedState extends MainPageState {
  final List? imageFilesList;
  final List<File>? videoFilesList;

  const GalleryFilesLoadedState(
      {required this.imageFilesList, required this.videoFilesList});
  @override
  List<Object?> get props => [imageFilesList, videoFilesList];
}

// class GalleryDownloadedSuccessState extends MainPageState {
//   final bool isVideo;

//   const GalleryDownloadedSuccessState({required this.isVideo});
//   @override
//   List<Object?> get props => [isVideo];
// }

class ThemeModeChangedState extends MainPageState {
  final ThemeMode themeMode;

  const ThemeModeChangedState(this.themeMode);
  @override
  List<Object?> get props => [themeMode];
}

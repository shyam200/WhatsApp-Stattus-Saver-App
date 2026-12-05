import 'dart:developer';

import 'package:flutter/services.dart';

///This is wrapper class over Method [Platform channel] to [call kotlin native code]
class WSPlatformChannel {
  static const MethodChannel channel =
      MethodChannel("com.example.whats_app_status_saver/wsData");

  static const kCheckDirectoryPermission = "checkedDirPermission";
  static const kGetCacheFiles = "getCacheFiles";
  static const kGetDirectoryPermission = "getDirectoryPermission";
  static const kGenerateVideoThumbnail = "generateVideoThumbnail";
  static const kGetVideoDurations = "getVideoDurations";
  static const kOpenWhatsApp = "openWhatsApp";

  /// Durations of the given local videos, index-aligned with [paths];
  /// `null` where the duration couldn't be read.
  Future<List<Duration?>> getVideoDurations(List<String> paths) async {
    if (paths.isEmpty) return [];
    try {
      final result = await channel
          .invokeListMethod<int>(kGetVideoDurations, {'paths': paths});
      return [
        for (final ms in result ?? <int>[])
          ms >= 0 ? Duration(milliseconds: ms) : null,
      ];
    } catch (ex) {
      log('Unable to read video durations \n$ex');
      return List.filled(paths.length, null);
    }
  }

  /// Opens WhatsApp (or WhatsApp Business). Returns false if not installed.
  Future<bool> openWhatsApp() async {
    try {
      return await channel.invokeMethod<bool>(kOpenWhatsApp) ?? false;
    } catch (ex) {
      log('Unable to open WhatsApp \n$ex');
      return false;
    }
  }

  /// Generates a WebP thumbnail of the local video at [videoPath], writes it
  /// to [outputPath] and returns that path.
  ///
  /// [maxSize] is the longest side in pixels (0 keeps the original size).
  /// Throws a [PlatformException] if the thumbnail can't be generated.
  Future<String?> generateVideoThumbnail({
    required String videoPath,
    required String outputPath,
    int maxSize = 0,
    int quality = 75,
  }) {
    return channel.invokeMethod<String>(kGenerateVideoThumbnail, {
      'video': videoPath,
      'output': outputPath,
      'maxSize': maxSize,
      'quality': quality,
    });
  }

  //Call native method to check if permission of the WS directory is allowed of not
  Future<bool> isPermissionAllowed() async {
    try {
      return await channel.invokeMethod(kCheckDirectoryPermission);
    } catch (ex) {
      log("Unable to invoke check directory permission \nex");
    }
    return false;
  }

  Future<bool> getDirectoryPermission() async {
    try {
      return await channel.invokeMethod(kGetDirectoryPermission);
    } catch (ex) {
      log("Unable to invoke get directory permission \nex");
    }
    return false;
  }

//call method to invoke the method from native code
  Future getCacheFilesPath<T>() async {
    try {
      return await channel.invokeMethod(kGetCacheFiles);
    } catch (ex) {
      log('Unable to invoke getCache Files code \n$ex');
    }
  }
}

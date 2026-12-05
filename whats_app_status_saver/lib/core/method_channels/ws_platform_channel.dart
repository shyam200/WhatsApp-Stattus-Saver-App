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

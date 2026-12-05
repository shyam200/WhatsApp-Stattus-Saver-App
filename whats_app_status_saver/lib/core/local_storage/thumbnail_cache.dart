import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../method_channels/ws_platform_channel.dart';

/// File-based cache for video thumbnails.
///
/// Each thumbnail is stored in the app's cache directory under a name derived
/// from the video's path, size and last-modified time. A thumbnail is reused
/// only if it was generated from that exact file, so new statuses get fresh
/// thumbnails even when the number of videos hasn't changed, and only missing
/// thumbnails are generated. If the OS clears the cache directory, thumbnails
/// are simply regenerated on the next load.
class ThumbnailCache {
  static const String _dirName = 'video_thumbnails';
  static const String _ext = '.webp';

  /// Longest side of a generated thumbnail. The grid shows several per row,
  /// so this is plenty sharp while keeping files and decode memory small.
  static const int _maxSize = 512;
  static const int _quality = 70;

  /// How many thumbnails are generated at the same time.
  static const int _parallelism = 3;

  final WSPlatformChannel platformChannel;
  Directory? _dir;

  ThumbnailCache({required this.platformChannel});

  Future<Directory> _cacheDir() async {
    final existing = _dir;
    if (existing != null) return existing;
    final dir = Directory('${(await getTemporaryDirectory()).path}/$_dirName');
    await dir.create(recursive: true);
    return _dir = dir;
  }

  /// Returns one thumbnail per video, in the same order as [videos].
  ///
  /// A video whose thumbnail can't be generated gets an empty `File('')`
  /// placeholder so indices stay aligned with [videos]. Thumbnails of videos
  /// no longer in [videos] (expired statuses) are deleted.
  Future<List<File>> thumbnailsFor(List<File> videos) async {
    final dir = await _cacheDir();
    final targets = [
      for (final video in videos)
        File('${dir.path}/${await _keyFor(video)}$_ext'),
    ];
    final thumbnails = List<File>.filled(videos.length, File(''));

    // A few workers pull the next video from a shared index, so several
    // thumbnails are generated at once (native side decodes on a background
    // pool) without decoding every video simultaneously.
    var next = 0;
    Future<void> worker() async {
      while (next < videos.length) {
        final i = next++;
        thumbnails[i] = await _getOrGenerate(videos[i], targets[i]);
      }
    }

    await Future.wait(
        List.generate(videos.length.clamp(0, _parallelism), (_) => worker()));

    await _prune(dir, {for (final t in targets) t.path});
    return thumbnails;
  }

  Future<File> _getOrGenerate(File video, File target) async {
    try {
      if (await target.exists() && await target.length() > 0) return target;
      final path = await platformChannel.generateVideoThumbnail(
        videoPath: video.path,
        outputPath: target.path,
        maxSize: _maxSize,
        quality: _quality,
      );
      return path == null ? File('') : File(path);
    } catch (e) {
      log('thumbnail generation failed for ${video.path}: $e');
      return File('');
    }
  }

  /// Stable key for a specific version of a video file.
  Future<String> _keyFor(File video) async {
    var identity = video.path;
    try {
      final stat = await video.stat();
      identity =
          '$identity|${stat.size}|${stat.modified.millisecondsSinceEpoch}';
    } catch (_) {
      // Fall back to the path alone if the file can't be stat'ed.
    }
    return _fnv1a64(identity);
  }

  /// Deletes cached thumbnails that don't belong to any current video.
  Future<void> _prune(Directory dir, Set<String> keep) async {
    try {
      await for (final entity in dir.list()) {
        if (entity is File && !keep.contains(entity.path)) {
          await entity.delete();
        }
      }
    } catch (e) {
      log('thumbnail cache prune failed: $e');
    }
  }

  /// Deletes every cached thumbnail.
  Future<void> clear() async {
    try {
      final dir = await _cacheDir();
      if (await dir.exists()) await dir.delete(recursive: true);
      _dir = null;
    } catch (e) {
      log('thumbnail cache clear failed: $e');
    }
  }

  /// 64-bit FNV-1a hash as hex. Stable across app runs, unlike String.hashCode.
  static String _fnv1a64(String input) {
    var hash =
        -0x340d631b7bdddcdb; // FNV offset basis 0xcbf29ce484222325 as signed 64-bit.
    for (final byte in utf8.encode(input)) {
      hash ^= byte;
      hash *= 0x100000001b3; // Dart VM ints wrap at 64 bits.
    }
    String hex32(int v) => (v & 0xFFFFFFFF).toRadixString(16).padLeft(8, '0');
    return hex32(hash >> 32) + hex32(hash);
  }
}

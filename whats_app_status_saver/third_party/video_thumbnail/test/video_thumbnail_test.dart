import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:video_thumbnail/video_thumbnail.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const MethodChannel channel = MethodChannel('plugins.justsoft.xyz/video_thumbnail');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  setUp(() {
    messenger.setMockMethodCallHandler(channel, (MethodCall methodCall) async {
      final m = methodCall.method;
      final a = methodCall.arguments;

      return '$m=${a["video"]}:${a["path"]}:${a["format"]}:${a["maxh"]}:${a["quality"]}';
    });
  });

  tearDown(() {
    messenger.setMockMethodCallHandler(channel, null);
  });

  test('thumbnailFile', () async {
    expect(
        await VideoThumbnail.thumbnailFile(
            video: 'video',
            thumbnailPath: 'path',
            imageFormat: ImageFormat.jpeg,
            maxWidth: 123,
            maxHeight: 123,
            quality: 45),
        'file=video:path:0:123:45');
  });
}

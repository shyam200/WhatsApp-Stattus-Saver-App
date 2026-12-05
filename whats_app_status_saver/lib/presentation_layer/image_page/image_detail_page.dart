import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../business_layer/image_page_bloc/image_page_bloc.dart';
import '../../business_layer/image_page_bloc/image_page_event.dart';
import '../../business_layer/image_page_bloc/image_page_state.dart';
import '../../core/local_storage/saved_status_store.dart';
import '../../injection/injection_container.dart';
import '../widgets/detail_view_chrome.dart';
import '../widgets/status_detail_route.dart';
import '../../l10n/l10n.dart';

/// Full-screen, swipeable viewer for status images with pinch-to-zoom.
class ImageDetailPage extends StatefulWidget {
  final File image;
  final int index;
  final List imageList;
  final ImagePageBloc bloc;
  const ImageDetailPage(
      {super.key,
      required this.index,
      required this.imageList,
      required this.image,
      required this.bloc});

  @override
  State<ImageDetailPage> createState() => _ImageDetailPageState();
}

class _ImageDetailPageState extends State<ImageDetailPage> {
  late final PageController _pageController;
  late int _currentIndex;
  bool _showControls = true;

  List<File> get _images => widget.imageList.cast<File>();
  File get _currentImage => _images[_currentIndex];

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.index;
    _pageController = PageController(initialPage: widget.index);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener(
      bloc: widget.bloc,
      listener: (context, state) {
        if (state is GalleryImageDownloadedSuccessState) {
          showSavedSnackBar(context, context.l10n.imageSaved);
        }
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                onTap: () => setState(() => _showControls = !_showControls),
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _images.length,
                  onPageChanged: (i) => setState(() => _currentIndex = i),
                  itemBuilder: (_, i) => _ZoomableImage(file: _images[i]),
                ),
              ),
            ),
            _fadingControl(
              alignment: Alignment.topCenter,
              child: DetailTopBar(
                label: _images.length > 1
                    ? '${_currentIndex + 1} / ${_images.length}'
                    : null,
              ),
            ),
            _fadingControl(
              alignment: Alignment.bottomCenter,
              child: ValueListenableBuilder<Set<String>>(
                valueListenable: di<SavedStatusStore>().saved,
                builder: (context, _, __) => DetailActionBar(
                  isSaved: di<SavedStatusStore>().isSaved(_currentImage.path),
                  onSave: _onDownloadTap,
                  onShare: _onShareTap,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Controls fade out (and stop taking touches) when the image is tapped.
  Widget _fadingControl({required Alignment alignment, required Widget child}) {
    return Align(
      alignment: alignment,
      child: IgnorePointer(
        ignoring: !_showControls,
        child: AnimatedOpacity(
          opacity: _showControls ? 1 : 0,
          duration: const Duration(milliseconds: 200),
          child: child,
        ),
      ),
    );
  }

  // Act on the image currently on screen, not the one the viewer opened with.
  void _onDownloadTap() {
    widget.bloc.add(StatusImageDownloadEvent(url: _currentImage.path));
  }

  void _onShareTap() {
    widget.bloc.add(StatusImageShareEvent(_currentImage));
  }
}

class _ZoomableImage extends StatelessWidget {
  final File file;

  const _ZoomableImage({required this.file});

  @override
  Widget build(BuildContext context) {
    return InteractiveViewer(
      minScale: 1,
      maxScale: 4,
      child: Center(
        child: Hero(
          tag: statusHeroTag(file),
          child: Image.file(file, fit: BoxFit.contain),
        ),
      ),
    );
  }
}

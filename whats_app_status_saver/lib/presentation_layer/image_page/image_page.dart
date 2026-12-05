import 'dart:io';

import 'package:flutter/material.dart';

import '../../business_layer/image_page_bloc/image_page_bloc.dart';
import '../../core/local_storage/saved_status_store.dart';
import '../../injection/injection_container.dart';
import '../widgets/open_whatsapp.dart';
import '../widgets/status_detail_route.dart';
import '../widgets/status_grid.dart';
import '../widgets/ws_empty_state.dart';
import 'image_detail_page.dart';
import '../../l10n/l10n.dart';

class ImagePage extends StatefulWidget {
  final List imagesList;

  /// Pull-to-refresh handler; reloads statuses from WhatsApp.
  final RefreshCallback? onRefresh;

  const ImagePage({super.key, required this.imagesList, this.onRefresh});

  @override
  State<ImagePage> createState() => _ImagePageState();
}

class _ImagePageState extends State<ImagePage> {
  late ImagePageBloc _imagePageBloc;
  final SavedStatusStore _savedStore = di<SavedStatusStore>();

  @override
  void initState() {
    super.initState();
    _imagePageBloc = di<ImagePageBloc>();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // The main page paints the background.
      backgroundColor: Colors.transparent,
      body: _buildImageBody(),
    );
  }

  Widget _buildImageBody() {
    if (widget.imagesList.isEmpty) {
      return WSEmptyState(
        icon: Icons.photo_library_outlined,
        title: context.l10n.noImagesTitle,
        message: context.l10n.noStatusesText,
        onRefresh: widget.onRefresh,
        action: WSEmptyStateButton(
          icon: Icons.open_in_new_rounded,
          label: context.l10n.openWhatsApp,
          onPressed: () => openWhatsAppOrNotify(context),
        ),
      );
    }
    final images = widget.imagesList.cast<File>();
    // Rebuilds when a status is saved, so its tick appears straight away.
    return ValueListenableBuilder<Set<String>>(
      valueListenable: _savedStore.saved,
      builder: (context, _, __) => StatusGrid(
        files: images,
        saved: [for (final f in images) _savedStore.isSaved(f.path)],
        onTap: _navigateImageDetailView,
        onRefresh: widget.onRefresh,
      ),
    );
  }

  void _navigateImageDetailView(int index) {
    Navigator.of(context).push(statusDetailRoute(ImageDetailPage(
      bloc: _imagePageBloc,
      index: index,
      imageList: widget.imagesList,
      image: widget.imagesList[index],
    )));
  }
}

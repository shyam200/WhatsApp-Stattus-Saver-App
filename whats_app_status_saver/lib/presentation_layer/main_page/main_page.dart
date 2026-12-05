import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../business_layer/main_page_bloc/main_page_bloc.dart';
import '../../business_layer/main_page_bloc/main_page_event.dart';
import '../../business_layer/main_page_bloc/main_page_state.dart';
import '../../core/widgets/ws_common_dialog.dart';
import '../../core/local_storage/saved_status_store.dart';
import '../../injection/injection_container.dart';
import '../../resources/dimension_keys.dart';
import '../../resources/images.dart';
import '../../resources/string_keys.dart';
import '../../resources/text_styles.dart';
import '../../resources/ws_colors.dart';
import '../image_page/image_page.dart';
import '../video_page/video_page.dart';
import '../widgets/status_grid.dart';
import '../widgets/ws_empty_state.dart';
import 'widgets/ws_bottom_nav_bar.dart';
import 'widgets/ws_drawer.dart';
import '../../l10n/l10n.dart';

class Mainpage extends StatefulWidget {
  const Mainpage({super.key});

  @override
  State<Mainpage> createState() => _MainpageState();
}

class _MainpageState extends State<Mainpage> with WidgetsBindingObserver {
  late MainPageBloc _mainPageBloc;
  List? imagesList;
  List<File>? videosList;
  bool isPermissionGranted = false;
  int _currentIndex = 0;
  bool isAndroidBelow10 = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _mainPageBloc = di<MainPageBloc>();
    //Fire initial event on start up to check if permission is given or not if not then ask permission
    // _mainPageBloc.add(GetGalleryPermissionEvent());

    SchedulerBinding.instance.addPostFrameCallback((_) {
      _mainPageBloc.add(const CheckGalleryPermissionStatusEvent());
    });
  }

  //ApplifeCylcle state to syn directories each time when user comes forground
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (AppLifecycleState.resumed == state) {
      _mainPageBloc
          .add(const CheckGalleryPermissionStatusEvent(isResumeState: true));
      //clearing the thumbnails images while
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer(
      bloc: _mainPageBloc,
      listener: (context, state) {
        if (state is GalleryFilesLoadedState) {
          imagesList = state.imageFilesList;
          videosList = state.videoFilesList;
          // Forget saved ticks for statuses that have expired.
          di<SavedStatusStore>().retainOnly([
            for (final f in imagesList ?? const []) (f as File).path,
            for (final f in videosList ?? const <File>[]) f.path,
          ]);
        } else if (state is GalleryPermissionAllowedState) {
          isPermissionGranted = true;
          _mainPageBloc.add(GetWsFilesEvent());
        } else if (state is GalleryPermissionNotAllowedState) {
          isPermissionGranted = false;
          isAndroidBelow10 = state.isAndroidBelow10;
          if (!state.isResumeState) {
            _showSeekPermissionDialog();
          }
        } else if (state is TechnicalErrorState) {
          //Permission not granted, reason could be:-
          // status directory not found since whatsApp not installed
          // whatsApp installed but not setUp yet
          _showErrorDialog();
        }
      },
      builder: (context, state) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        return Scaffold(
          backgroundColor: isDark
              ? WSColors.pageBackgroundDark
              : WSColors.pageBackgroundLight,
          appBar: _buildAppBar(isDark),
          drawer: WSDrawer(
            bloc: _mainPageBloc,
          ),
          body: Stack(
            children: [
              !isPermissionGranted
                  ? _buildNoPermissionBody()
                  // Skeleton only on the first load; later reloads (refresh,
                  // returning to the app) keep the current grid on screen.
                  : state is MainPageLoadingState && !_hasLoadedOnce
                      ? const StatusGridSkeleton()
                      : _getNavigationBarItemBody()[_currentIndex],
            ],
          ),
          bottomNavigationBar: WSBottomNavBar(
            items: _getNavigationBarItems(),
            currentIndex: _currentIndex,
            onTap: _onNavigationBarTapped,
          ),
        );
      },
    );
  }

  List<WSNavItem> _getNavigationBarItems() {
    // Counts are shown once the statuses folder is accessible.
    return [
      WSNavItem(
        icon: Icons.photo_library_outlined,
        selectedIcon: Icons.photo_library_rounded,
        label: context.l10n.imagesTab,
        count: isPermissionGranted ? imagesList?.length : null,
      ),
      WSNavItem(
        icon: Icons.play_circle_outline_rounded,
        selectedIcon: Icons.play_circle_rounded,
        label: context.l10n.videosTab,
        count: isPermissionGranted ? videosList?.length : null,
      ),
    ];
  }

  List<Widget> _getNavigationBarItemBody() {
    return [
      ImagePage(
        imagesList: imagesList ?? [],
        onRefresh: _onRefresh,
      ),
      Videopage(
        filesList: videosList ?? [],
        onRefresh: _onRefresh,
      )
    ];
  }

  PreferredSizeWidget _buildAppBar(bool isDark) {
    return AppBar(
      elevation: 0,
      scrolledUnderElevation: 0,
      iconTheme: const IconThemeData(color: Colors.white),
      flexibleSpace: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? [Colors.grey[850]!, Colors.grey[900]!]
                : const [WSColors.darkGreenColor, WSColors.deepGreenColor],
          ),
        ),
      ),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            StringKeys.wsAppTitle,
            style: TextStyle(
              fontFamily: 'Montserrat',
              fontWeight: FontWeight.w700,
              fontSize: 20,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            context.l10n.appSubtitle,
            style: const TextStyle(
              fontFamily: 'Montserrat',
              fontSize: 12,
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoPermissionBody() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = isDark ? WSColors.lightGreenColor : WSColors.darkGreenColor;
    return WSEmptyState(
      icon: Icons.folder_open_rounded,
      title: context.l10n.permissionTitle,
      message: context.l10n.permissionCardText,
      action: SizedBox(
        width: double.infinity,
        height: 52,
        child: FilledButton.icon(
          style: FilledButton.styleFrom(
            backgroundColor: accent,
            foregroundColor: Colors.white,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            textStyle: const TextStyle(
              fontFamily: 'Montserrat',
              fontWeight: FontWeight.w700,
              fontSize: 16,
            ),
          ),
          onPressed: _showSeekPermissionDialog,
          icon: const Icon(Icons.lock_open_rounded),
          label: Text(context.l10n.allowPermission),
        ),
      ),
    );
  }

  _showSeekPermissionDialog() {
    showDialog(
        context: context,
        builder: (_) {
          return WSCommonDialog(
              headingText: isAndroidBelow10
                  ? context.l10n.allowPermission
                  : context.l10n.permissionDialogHeading,
              subHeadingText: isAndroidBelow10
                  ? null
                  : context.l10n.permissionDialogSubHeading,
              body: isAndroidBelow10
                  ? Text(
                      context.l10n.permissionDialogOlderAndroid,
                      style: appTextTheme(context)
                          .bodyMedium
                          ?.copyWith(color: Colors.blueGrey[800]),
                    )
                  : SizedBox(
                      height: DimensionKeys.permissionDialogHeight,
                      width: MediaQuery.of(context).size.width - 40,
                      child: Image.asset(
                        Images.wsPermissionImg,
                        fit: BoxFit.fill,
                      ),
                    ),
              showPositiveBtn: true,
              showNegativeBtn: true,
              positiveBtnText: context.l10n.allow,
              positiveBtnCallback: () {
                _mainPageBloc.add(GetGalleryPermissionEvent());
                Navigator.of(context).pop();
              });
        });
  }

  bool get _hasLoadedOnce => imagesList != null || videosList != null;

  /// Pull-to-refresh: reload statuses and finish when the new list arrives.
  Future<void> _onRefresh() async {
    final done = _mainPageBloc.stream.firstWhere(
        (s) => s is GalleryFilesLoadedState || s is TechnicalErrorState);
    _mainPageBloc.add(GetWsFilesEvent());
    try {
      await done.timeout(const Duration(seconds: 20));
    } catch (_) {
      // Stop the spinner even if loading never reports back.
    }
  }

  void _onNavigationBarTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  void _showErrorDialog() {
    showDialog(
        context: context,
        builder: (_) {
          return WSCommonDialog(
            headingText: context.l10n.errorTitle,
            body: Text(context.l10n.whatsAppNotSetUp,
                style: appTextTheme(context)
                    .bodyMedium
                    ?.copyWith(color: Colors.blueGrey[900])),
            showPositiveBtn: true,
          );
        });
  }
}

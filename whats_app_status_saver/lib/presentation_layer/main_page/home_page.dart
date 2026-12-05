import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../business_layer/main_page_bloc/main_page_bloc.dart';
import '../../business_layer/main_page_bloc/main_page_state.dart';
import '../../core/app_theme/theme_preference.dart';
import '../../core/app_theme/ws_app_theme.dart';
import '../../core/singleton/ws_app_data.dart';
import '../../injection/injection_container.dart';
import '../../l10n/l10n.dart';
import '../../resources/string_keys.dart';
import '../../resources/ws_colors.dart';
import 'main_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final WsAppData _appData = di<WsAppData>();

  @override
  void initState() {
    super.initState();
    _appData.themeMode = di<ThemePreference>().load();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MainPageBloc, MainPageState>(
      bloc: di<MainPageBloc>(),
      // Only the theme affects the app shell.
      buildWhen: (_, state) => state is ThemeModeChangedState,
      builder: (context, state) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: WSAppTheme.light(),
          darkTheme: WSAppTheme.dark(),
          themeMode: _appData.themeMode,
          // Follows the phone's language (English or Hindi, else English).
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          onGenerateTitle: (context) => StringKeys.wsAppTitle,
          color: WSColors.lightGreenColor,
          home: const Mainpage(),
        );
      },
    );
  }
}

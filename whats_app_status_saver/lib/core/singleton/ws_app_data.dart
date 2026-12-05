import 'package:flutter/material.dart';

/// [Singleton] class to hold the [common used data] across the app
class WsAppData {
  /// Current theme mode; the app rebuilds with it when it changes.
  ThemeMode themeMode = ThemeMode.system;
}

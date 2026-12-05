import 'dart:io';

import 'package:flutter/material.dart';

/// Hero tag shared by a grid tile and its full-screen viewer, so the tile
/// expands into the viewer and flies back on close.
String statusHeroTag(File file) => 'status-hero-${file.path}';

/// Route for opening a status: the black viewer fades in over the grid with a
/// slight zoom, while the tapped tile's [Hero] expands into place.
Route<T> statusDetailRoute<T>(Widget page) {
  return PageRouteBuilder<T>(
    transitionDuration: const Duration(milliseconds: 380),
    reverseTransitionDuration: const Duration(milliseconds: 300),
    pageBuilder: (_, __, ___) => page,
    transitionsBuilder: (_, animation, __, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.97, end: 1).animate(curved),
          child: child,
        ),
      );
    },
  );
}

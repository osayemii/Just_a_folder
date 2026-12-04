import 'package:flutter/material.dart';

import 'constants/app_colors.dart';
import 'appearance_controller.dart';
import 'wallpaper_layer.dart';
import 'wallpaper/wallpaper.dart';

/// Paints the wallpaper behind everything the app shows.
///
/// Installed through [MaterialApp.builder], which wraps the whole navigator
/// rather than the `home` widget: one instance then covers every route,
/// including ones pushed after the build, without any of them knowing a
/// wallpaper exists. A background image is content rather than a theme value,
/// which is why it is not done in the ThemeData.
class WallpaperHost extends StatelessWidget {
  const WallpaperHost({
    super.key,
    required this.appearance,
    required this.wallpaper,
    required this.child,
  });

  final AppearanceController appearance;
  final Wallpaper? wallpaper;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    // The base colour is painted unconditionally, before any wallpaper.
    //
    // This is load-bearing now that screen Scaffolds are transparent: a Scaffold
    // with a transparent background paints nothing, so with no wallpaper there
    // was nothing between it and the platform window - and the window
    // background is white. Every screen would have gone white the moment the
    // wallpaper was cleared.
    //
    // It also means the wallpaper sits on a known colour rather than on
    // whatever the host window happens to default to, which is what keeps the
    // app's dark palette intact on platforms that default to white.
    return Stack(
      fit: StackFit.expand,
      children: [
        const ColoredBox(color: AppColors.background),
        if (wallpaper != null)
          RepaintBoundary(
            child: WallpaperLayer(wallpaper: wallpaper!),
          ),
        child,
      ],
    );
  }
}

import 'package:flutter/material.dart';

import 'appearance_controller.dart';
import 'wallpaper/wallpaper.dart';
import 'wallpaper/wallpaper_painter.dart';

/// Paints the selected wallpaper behind the app.
///
/// Kept in a Stack with a [fit] of expand and no gesture handling, so it never
/// intercepts touches: it is purely decorative and the app's own scroll views
/// and buttons sit above it untouched.
class WallpaperLayer extends StatelessWidget {
  const WallpaperLayer({super.key, required this.wallpaper});

  final Wallpaper wallpaper;

  /// How strongly the wallpaper itself shows through.
  ///
  /// The app's body text is light on a dark base, so a wallpaper at full
  /// strength competes with it - headings stop being the brightest thing on
  /// screen and long descriptions get hard to track. Fading the artwork back
  /// lets the palette stay legible while the image still reads as a background.
  ///
  /// Applied to the artwork only, **not** to the whole layer. Wrapping the
  /// stack in an [Opacity] would fade the scrim along with the image, which is
  /// backwards: the scrim is what protects text contrast, so fading it makes
  /// readability worse rather than better.
  static const double artworkOpacity = 0.55;

  @override
  Widget build(BuildContext context) {
    final scrim = context.wallpaperTheme?.scrim;

    return Stack(
      fit: StackFit.expand,
      children: [
        Opacity(
          opacity: artworkOpacity,
          child: wallpaper.preset != null
              ? CustomPaint(
                  painter: WallpaperPainter(wallpaper.preset!, preview: false),
                )
              : _CustomImage(provider: wallpaper.provider),
        ),
        if (scrim != null) DecoratedBox(decoration: BoxDecoration(gradient: scrim)),
      ],
    );
  }
}

class _CustomImage extends StatelessWidget {
  const _CustomImage({this.provider});

  final ImageProvider? provider;

  @override
  Widget build(BuildContext context) {
    final image = provider;
    if (image == null) return const SizedBox.shrink();

    // `gaplessPlayback` keeps the previous frame while a new image resolves, so
    // switching wallpapers does not flash the base colour through.
    return Image(
      image: image,
      fit: BoxFit.cover,
      gaplessPlayback: true,
    );
  }
}

import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';

import 'anchors.dart';

class Wallpaper {
  /// Not `const`, unlike most value models here, because [Wallpaper] carries a
  /// lazily-populated decode cache ([_bytes], [_provider]) and a `const`
  /// constructor forbids mutable fields. Only [kWallpaperPresets] wanted
  /// constness, and it is just five entries constructed once at startup - losing
  /// the `const` costs nothing measurable.
  Wallpaper({
    required this.id,
    required this.label,
    required this.desc,
    required this.anchors,
    this.preset,
    this.dataUrl,
  });

  final String id;
  final String label;
  final String desc;
  final Anchors anchors;
  final String? preset;
  final String? dataUrl;

  bool get isCustom => preset == null;

  Uint8List? _bytes;
  ImageProvider? _provider;

  /// The decoded image, decoded once and kept.
  ///
  /// [dataUrl] is a base64 payload, and decoding it produces a *new*
  /// [MemoryImage] every call - so a widget that rebuilt it on each frame would
  /// re-run base64 decode and, worse, hand Flutter a different image cache key
  /// each time. Every rebuild would therefore miss the cache and re-decode the
  /// photo. Caching both the bytes and the provider means the same key is
  /// reused, so the second paint is free and the decoded image survives.
  ///
  /// Deliberately not `late final` on the constructor side: this is a `const`
  /// class, and a lazily initialised mutable cache is the one thing it may
  /// carry.
  Uint8List? get bytes {
    final source = dataUrl;
    if (source == null) return null;
    if (_bytes != null) return _bytes;

    final index = source.indexOf('base64,');
    if (index == -1) return null;
    try {
      return _bytes = base64Decode(source.substring(index + 7));
    } catch (_) {
      return null;
    }
  }

  /// An [ImageProvider] over [bytes], or null when there is nothing to show.
  ///
  /// Exposed so the image can be pre-cached during startup - see
  /// `main.dart`. Pre-caching is what removes the delay on first paint, because
  /// the decode has already happened by the time a page asks for it.
  ImageProvider? get provider {
    final decoded = bytes;
    if (decoded == null) return null;
    return _provider ??= MemoryImage(decoded);
  }

  Map<String, dynamic> toJson() =>
      {'src': dataUrl, 'anchors': anchors.toJson()};

  static Wallpaper? customFromJson(Map<String, dynamic>? json) {
    if (json == null) return null;
    final src = json['src'];
    if (src is! String || src.isEmpty) return null;
    final anchors = Anchors.fromJson(
      json['anchors'] is Map<String, dynamic>
          ? json['anchors'] as Map<String, dynamic>
          : null,
    );
    if (anchors == null) return null;
    return Wallpaper(
      id: 'custom',
      label: 'My image',
      desc: 'Your own picture, with matching colours.',
      anchors: anchors,
      dataUrl: src,
    );
  }
}

/// Built once at startup. Not `const` - see [Wallpaper]'s constructor.
///
/// Each entry is still `final`, so the list cannot be mutated; only the
/// per-instance decode cache is mutable.
final List<Wallpaper> kWallpaperPresets = [
  Wallpaper(
    id: 'aurora',
    label: 'Aurora',
    desc: 'Green ribbons over a starlit sky.',
    preset: 'aurora',
    anchors: Anchors(deep: [5, 8, 20], mid: [14, 34, 56], light: [186, 255, 232]),
  ),
  Wallpaper(
    id: 'sunset',
    label: 'Sunset ridge',
    desc: 'Warm sun sinking behind the hills.',
    preset: 'sunset',
    anchors: Anchors(deep: [34, 14, 44], mid: [176, 70, 88], light: [255, 226, 184]),
  ),
  Wallpaper(
    id: 'lagoon',
    label: 'Lagoon',
    desc: 'Deep water fading into bright teal.',
    preset: 'lagoon',
    anchors: Anchors(deep: [3, 26, 50], mid: [16, 104, 130], light: [196, 246, 240]),
  ),
  Wallpaper(
    id: 'blossom',
    label: 'Blossom',
    desc: 'Soft pastel blooms on a pale sky.',
    preset: 'blossom',
    anchors: Anchors(
      deep: [176, 130, 192],
      mid: [255, 214, 234],
      light: [255, 247, 251],
    ),
  ),
  Wallpaper(
    id: 'dunes',
    label: 'Dunes',
    desc: 'Golden desert light and warm sand.',
    preset: 'dunes',
    anchors: Anchors(
      deep: [146, 88, 52],
      mid: [240, 196, 148],
      light: [255, 240, 214],
    ),
  ),
];

Wallpaper? presetById(String? id) {
  if (id == null) return null;
  for (final item in kWallpaperPresets) {
    if (item.id == id) return item;
  }
  return null;
}

import 'dart:convert';
import 'dart:io';

void main() {
  final bgDir = Directory(r'C:\bg');
  if (!bgDir.existsSync()) {
    print('C:\\bg directory not found');
    return;
  }

  final files = bgDir.listSync().whereType<File>().toList();
  print('Found ${files.length} total files in C:\\bg');

  // Specific keywords to exclude (Microsoft / Windows default wallpapers)
  final excludedKeywords = [
    'microsoft',
    'windows',
    'win10',
    'win11',
    'bg_10',
    'img0',
  ];

  // Map by file size to deduplicate identical images (e.g. bg_1 and bg_8)
  final seenSizes = <int>{};
  final candidates = <File>[];

  // First, look for known high-quality anime / fandom files in C:\bg
  final priorityKeywords = [
    'jujutsu',
    'yuji',
    'zenitsu',
    'zero-two',
    'kaneki',
    'naruto',
    'yahiko',
    'luffy',
    'evangelion',
    'wallhaven',
    'wallpaperflare',
    'wp',
  ];

  // Helper to check valid image extension
  bool isImage(String path) {
    final lower = path.toLowerCase();
    return lower.endsWith('.jpg') ||
        lower.endsWith('.jpeg') ||
        lower.endsWith('.png') ||
        lower.endsWith('.webp');
  }

  // Helper to check if file is excluded
  bool isExcluded(File f) {
    final name = f.path.split(Platform.pathSeparator).last.toLowerCase();
    // Exclude Windows 10 wallpaper specifically by length (~116200 bytes)
    final len = f.lengthSync();
    if (len == 116200) return true;
    for (final kw in excludedKeywords) {
      if (name.contains(kw)) return true;
    }
    return false;
  }

  // Sort files: prioritized anime/fandom files first, then by reasonable file size (< 6MB)
  files.sort((a, b) {
    final aName = a.path.toLowerCase();
    final bName = b.path.toLowerCase();
    final aScore = priorityKeywords.where((kw) => aName.contains(kw)).length;
    final bScore = priorityKeywords.where((kw) => bName.contains(kw)).length;
    if (aScore != bScore) return bScore.compareTo(aScore);
    return a.lengthSync().compareTo(b.lengthSync());
  });

  for (final file in files) {
    if (!isImage(file.path)) continue;
    if (isExcluded(file)) continue;

    final size = file.lengthSync();
    // Ignore tiny thumbnails (< 30KB) and massive uncompressed files (> 8MB)
    if (size < 30000 || size > 8000000) continue;
    if (seenSizes.contains(size)) continue; // Deduplicate identical files!

    seenSizes.add(size);
    candidates.add(file);
    if (candidates.length >= 21) break;
  }

  print('Selected ${candidates.length} unique fandom candidate images.');

  // Destination directories
  final webBgDir = Directory('web/bg');
  final assetsBgDir = Directory('assets/onboarding');
  final buildAssetsBgDir = Directory('build/flutter_assets/assets/onboarding');

  if (!webBgDir.existsSync()) webBgDir.createSync(recursive: true);
  if (!assetsBgDir.existsSync()) assetsBgDir.createSync(recursive: true);
  if (!buildAssetsBgDir.existsSync()) buildAssetsBgDir.createSync(recursive: true);

  // Clear old bg_*.jpg/png in web/bg and assets/onboarding
  for (final dir in [webBgDir, assetsBgDir, buildAssetsBgDir]) {
    for (final f in dir.listSync().whereType<File>()) {
      final name = f.path.split(Platform.pathSeparator).last;
      if (name.startsWith('bg_') && !name.endsWith('.svg')) {
        f.deleteSync();
      }
    }
  }

  final manifestList = <String>[];

  for (var i = 0; i < candidates.length; i++) {
    final src = candidates[i];
    final ext = src.path.split('.').last.toLowerCase();
    final fileName = 'bg_${i + 1}.$ext';

    // Copy to web/bg
    src.copySync('${webBgDir.path}/$fileName');
    // Copy to assets/onboarding
    src.copySync('${assetsBgDir.path}/$fileName');
    // Copy to build/flutter_assets/assets/onboarding
    src.copySync('${buildAssetsBgDir.path}/$fileName');

    manifestList.add(fileName);
    print('Copied #$i: ${src.path.split(Platform.pathSeparator).last} -> $fileName (${src.lengthSync()} bytes)');
  }

  // Update AssetManifest.json
  final manifestFiles = [
    File('build/flutter_assets/AssetManifest.json'),
    File('build/unit_test_assets/AssetManifest.json'),
  ];

  for (final mf in manifestFiles) {
    if (!mf.existsSync()) continue;
    final Map<String, dynamic> data = jsonDecode(mf.readAsStringSync());
    // Remove old bg_ keys
    data.removeWhere((k, _) => k.startsWith('assets/onboarding/bg_'));
    // Add all 21 new keys
    for (final fn in manifestList) {
      final key = 'assets/onboarding/$fn';
      data[key] = [key];
    }
    mf.writeAsStringSync(jsonEncode(data));
    print('Updated ${mf.path}: total keys = ${data.length}');
  }

  // Output Dart list format for onboarding_screen.dart
  print('\nDart list of filenames:');
  print(jsonEncode(manifestList));
}

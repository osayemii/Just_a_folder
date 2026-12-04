import 'dart:convert';
import 'dart:io';

void main() {
  final manifestFiles = [
    File('build/flutter_assets/AssetManifest.json'),
    File('build/unit_test_assets/AssetManifest.json'),
  ];

  for (final file in manifestFiles) {
    if (!file.existsSync()) continue;
    final Map<String, dynamic> data = jsonDecode(file.readAsStringSync());
    for (var i = 1; i <= 12; i++) {
      final ext = (i == 2 || i == 7) ? 'png' : 'jpg';
      final key = 'assets/onboarding/bg_$i.$ext';
      data[key] = [key];
    }
    file.writeAsStringSync(jsonEncode(data));
    print('Updated ${file.path}: ${data.length} entries');
  }
}

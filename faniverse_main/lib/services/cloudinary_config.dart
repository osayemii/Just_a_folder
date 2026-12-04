import 'cloudinary_service.dart';

/// The app-wide Cloudinary client.
///
/// Constructed with explicit values so the app uploads without needing
/// `--dart-define` flags at build time. The previous behaviour - reading
/// everything from `String.fromEnvironment` - meant a release APK built with a
/// plain `flutter build apk` shipped with no upload configuration and showed
/// "Cloudinary is not configured" on every Create Content screen.
///
/// Nothing here is a secret. A cloud name is a public hostname and the preset
/// is an **unsigned** upload preset, which Cloudinary treats as public and which
/// grants nothing beyond "upload files". The API secret must never appear in
/// this file or anywhere else in a client build: a Flutter app ships its Dart
/// source inside the binary, so a secret here is readable by anyone who
/// decompiles the APK.
///
/// To point a build at a different account instead, either edit these two
/// strings or keep them and pass overrides at build time - the dart-define
/// values win when present, so a CI build can override without a code change:
/// ```
/// flutter build apk --release \
///   --dart-define=CLOUDINARY_CLOUD_NAME=other_cloud \
///   --dart-define=CLOUDINARY_PRESET=other_preset
/// ```
///
/// The preset itself is created in the Cloudinary dashboard (Settings >
/// Upload > Upload presets) and must be set to **Unsigned**. A signed preset
/// would need the API secret to sign the request, which is exactly the thing
/// that must stay out of the client.
final cloudinaryService = CloudinaryService(
  cloudName: 'brbpmtm7',
  uploadPreset: 'faniverse-main',
);
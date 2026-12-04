import 'package:flutter/foundation.dart' show kIsWeb;

/// Whether [url] points at an HLS playlist rather than a single file.
///
/// HLS is a `.m3u8` index of segments. Android and iOS play it natively through
/// the platform media stack, so it works there. The web build does not: it
/// hands the URL to an HTML `<video>` element, and only Safari implements HLS
/// in that element. Chrome, Firefox and Edge cannot demux it at all and fail
/// with `MEDIA_ERR_SRC_NOT_SUPPORTED` / `DEMUXER_ERROR_COULD_NOT_PARSE`.
bool isHls(String url) {
  final path = Uri.tryParse(url)?.path ?? url;
  return path.toLowerCase().contains('.m3u8');
}

/// True when this URL cannot be played on the current platform.
///
/// True only for HLS on web. Everything else is attempted, because a genuine
/// network or codec failure should surface its own error rather than being
/// pre-empted by a guess.
bool cannotPlayHere(String url) => kIsWeb && isHls(url);

/// The message to show when playback is impossible.
///
/// Deliberately says *why* and *what would fix it*. The alternative - letting
/// `VideoPlayerController.initialize()` throw - surfaces a
/// `PlatformException` whose text ("The video has been found to be unsuitable")
/// describes a browser limitation as though the file were corrupt, which sends
/// whoever reads it looking for an encoding problem that does not exist.
///
/// Keys off [isHls] rather than [cannotPlayHere] on purpose: the platform gate
/// decides *whether* to refuse, while this decides *what to say*. An HLS URL
/// reaching this point already means the platform gate fired, so re-testing
/// `kIsWeb` here would only make the message untestable and would return the
/// generic string in any non-web context.
String playbackUnavailableMessage(String url) {
  if (isHls(url)) {
    return 'This video is streamed as HLS, which browsers cannot play. '
        'It works in the Android and iOS apps. On the web it needs a '
        'progressive MP4 version of the same asset.';
  }
  return 'Could not play this video';
}
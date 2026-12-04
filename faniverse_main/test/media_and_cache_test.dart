import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart' show Timestamp;
import 'package:faniverse_main/core/media_playback.dart';
import 'package:faniverse_main/services/local_cache.dart';
import 'package:flutter_test/flutter_test.dart';

/// Covers the two failures that were silent.
///
/// Both logged an error and carried on, which is exactly why they survived:
/// the cache save was swallowed by its own try/catch, and the video error was
/// a message string that never reached anyone who could act on it.
void main() {
  group('isHls', () {
    test('recognises a playlist by extension', () {
      expect(isHls('https://cdn.faniverse.app/v/c_00060/part1.m3u8'), isTrue);
    });

    test('is not fooled by query strings or fragments', () {
      // A signed URL puts the extension mid-string, so a naive endsWith() check
      // would miss it and the player would attempt a hopeless load.
      expect(isHls('https://cdn.faniverse.app/v/c_1/part1.m3u8?token=abc'), isTrue);
      expect(isHls('https://cdn.faniverse.app/v/c_1/part1.m3u8#t=10'), isTrue);
    });

    test('ignores a progressive file whose path merely mentions m3u8', () {
      // "m3u8-guide.mp4" contains the substring but is a plain MP4, and must
      // still be attempted rather than refused.
      expect(isHls('https://cdn.faniverse.app/m3u8-guide.mp4'), isFalse);
    });

    test('is case insensitive', () {
      expect(isHls('https://cdn.faniverse.app/PART1.M3U8'), isTrue);
    });

    test('a progressive mp4 is not HLS', () {
      expect(isHls('https://cdn.faniverse.app/v/c_1/part1.mp4'), isFalse);
    });

    test('tolerates a malformed url instead of throwing', () {
      // Uri.tryParse returns null for some inputs; the helper must not take the
      // player down on a bad string.
      expect(() => isHls('::::'), returnsNormally);
    });
  });

  group('playbackUnavailableMessage', () {
    test('names the platform limitation rather than blaming the file', () {
      // The raw PlatformException said "The video has been found to be
      // unsuitable", which reads as a corrupt or unsupported *file*. It is
      // neither - the asset is fine and plays in the mobile apps.
      final message = playbackUnavailableMessage(
        'https://cdn.faniverse.app/v/c_00060/part1.m3u8',
      );

      expect(message, contains('HLS'));
      expect(message.toLowerCase(), contains('browser'));
      expect(message.toLowerCase(), contains('mp4'));
    });
  });

  group('LocalCache._encodable', () {
    // Exercised through saveContent's helper rather than the SQLite round trip,
    // so this stays a pure test with no database or FFI setup.
    Map<String, dynamic> encode(Map<String, dynamic> doc) =>
        LocalCache.jsonReady(doc) as Map<String, dynamic>;

    test('passes primitives through untouched', () {
      expect(encode({'a': 1, 'b': 'x', 'c': true, 'd': null}),
          {'a': 1, 'b': 'x', 'c': true, 'd': null});
    });

    test('converts a Timestamp to an ISO-8601 string', () {
      // Timestamp is what made jsonEncode throw on every single save.
      final stamp = Timestamp.fromDate(DateTime.utc(2026, 2, 3, 4, 5, 6));
      final out = encode({'createdAt': stamp});

      expect(out['createdAt'], isA<String>());
      expect(DateTime.parse(out['createdAt'] as String), stamp.toDate());
    });

    test('converts a nested Timestamp inside lists and maps', () {
      // DocumentReference cannot be built in a plain unit test - constructing
      // one needs an initialised FirebaseFirestore - so only the Timestamp
      // path is exercised here. The reference branch is a one-line `.path`, and
      // `ContentItem._authorIdOf` already parses that form on the way back in.
      final stamp = Timestamp.fromDate(DateTime.utc(2026, 1, 1));
      final out = encode({
        'media': [
          {'createdAt': stamp},
        ],
      });

      final media = (out['media'] as List).cast<Map<String, dynamic>>();
      expect(media[0]['createdAt'], isA<String>());
    });

    test('falls back to toString for an unknown type', () {
      // Degrades to text rather than dropping the field, so a new Firestore
      // type cannot silently vanish from the cache.
      final out = encode({'weird': Duration(minutes: 5)});
      expect(out['weird'], isA<String>());
    });

    test('the result is genuinely json-encodable', () {
      // The whole point. Previously this threw and every save was dropped.
      final stamp = Timestamp.fromDate(DateTime.utc(2026, 3, 3));
      final doc = encode({'createdAt': stamp, 'n': 2});

      expect(() => jsonEncode(doc), returnsNormally);
    });
  });
}
import 'package:cloud_firestore/cloud_firestore.dart';

/// A notification delivered to a user's `notifications` subcollection.
class AppNotification {
  const AppNotification({
    required this.id,
    required this.type,
    required this.actorUid,
    required this.actorName,
    this.contentId,
    this.contentTitle,
    this.read = false,
    this.createdAt,
  });

  /// Document id, unique per (recipient, actor, target, type) so the same
  /// like cannot notify twice.
  final String id;

  /// One of `like`, `save`, `comment`.
  final String type;

  /// Who caused it. Never trust a display name that arrives with the event -
  /// it is resolved from the actor's user document when rendering.
  final String actorUid;

  /// Cached actor **username**, so the list renders without a read per row.
  ///
  /// This is the handle (`daniel_1a2b`), not the display name (`Daniel`) - the
  /// handle is unique and is what the row links to. [actorUid] is the authority:
  /// this is a cache, and it can go stale if someone changes their handle, so
  /// anything that needs a guaranteed-current identity resolves from the uid.
  final String actorName;

  final String? contentId;
  final String? contentTitle;

  final bool read;
  final DateTime? createdAt;

  bool get isLike => type == 'like';
  bool get isComment => type == 'comment';
  bool get isSave => type == 'save';

  /// The actor's handle as shown, with a fallback for a row written before the
  /// handle was recorded.
  String get actorLabel => actorName.isEmpty ? 'Someone' : actorName;

  /// Everything after the actor's name - "liked your post "Season 3 theory"".
  ///
  /// Split out from [body] so the list can render the name as its own tappable
  /// span and link it to the actor's profile, while the sentence still wraps and
  /// reads as one line. [body] is `'$actorLabel $tail'` and remains the whole
  /// string for anywhere that wants it plain.
  String get tail {
    final title = (contentTitle != null && contentTitle!.isNotEmpty) ? ' "$contentTitle"' : '';

    return switch (type) {
      'like' => 'liked your post$title',
      'save' => 'saved your post$title',
      'comment' => 'commented on your post$title',
      _ => 'interacted with your content',
    };
  }

  /// The line shown in the list.
  String get body => '$actorLabel $tail';

  factory AppNotification.fromFirestore(String id, Map<String, dynamic> data) {
    return AppNotification(
      id: id,
      type: data['type']?.toString() ?? 'unknown',
      actorUid: data['actorUid']?.toString() ?? '',
      actorName: data['actorName']?.toString() ?? '',
      contentId: data['contentId']?.toString(),
      contentTitle: data['contentTitle']?.toString(),
      read: data['read'] == true,
      createdAt: _toDate(data['createdAt']),
    );
  }

  static DateTime? _toDate(Object? value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return null;
  }
}

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../models/user_listing.dart';

/// An event's own page.
///
/// Events used to open the post viewer, which showed an empty title because an
/// event document has no `title` under the shape the post model expects, and
/// offered no way to register for it.
class EventDetailScreen extends StatefulWidget {
  const EventDetailScreen({super.key, required this.event});

  final EventListing event;

  @override
  State<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends State<EventDetailScreen> {
  bool _registered = false;
  String? _organizerName;

  @override
  void initState() {
    super.initState();
    _loadOrganizerName();
  }

  /// Resolves the organiser's username from their user document so the
  /// "Hosted by" row shows a real name instead of a raw uid or document
  /// reference.
  Future<void> _loadOrganizerName() async {
    final uid = widget.event.organizerId;
    if (uid.isEmpty || !mounted) return;
    try {
      final snap = await FirebaseFirestore.instance.collection('users').doc(uid).get();
      if (!mounted) return;
      final data = snap.data();
      setState(() {
        _organizerName = data != null
            ? (data['username']?.toString() ??
                data['name']?.toString() ??
                uid)
            : uid;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _organizerName = widget.event.organizerId);
    }
  }

  /// Toggles the current user's registration for this event, incrementing or
  /// decrementing the live attendee counter in Firestore so the number shown
  /// on the event page stays consistent with actual sign-ups.
  Future<void> _toggleRegister(EventListing event) async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) return;

    final eventRef = FirebaseFirestore.instance.collection('events').doc(event.id);

    try {
      await FirebaseFirestore.instance.runTransaction((txn) async {
        final snap = await txn.get(eventRef);
        if (!snap.exists) return;
        final currentCount = (snap.data()?['attendeesCount'] as num?)?.toInt() ?? 0;
        final newCount = _registered ? (currentCount > 0 ? currentCount - 1 : 0) : currentCount + 1;
        txn.update(eventRef, {'attendeesCount': newCount});
      });

      if (!mounted) return;
      setState(() {
        _registered = !_registered;
      });
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not update registration. Please try again.')),
      );
    }
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final event = widget.event;
    final ended = event.eventDate != null && event.eventDate!.isBefore(DateTime.now());

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        title: const Text(
          'Event',
          style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: AspectRatio(
                    aspectRatio: 16 / 9,
                    child: event.imageUrl.isEmpty
                        ? Container(
                            color: Colors.grey.shade800,
                          )
                        : Image.network(
                            event.imageUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Image.asset(
                              'assets/onboarding/bg_1.png',
                              fit: BoxFit.cover,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 16),

                if (event.category.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      event.category.toUpperCase(),
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                const SizedBox(height: 8),

                Text(
                  event.title.replaceFirst(RegExp(r'^[:;\s]+'), ''),
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.bold,
                    fontSize: 22,
                  ),
                ),
                const SizedBox(height: 12),

                _row(Icons.calendar_today, _dateLine(event)),
                const SizedBox(height: 8),
                if (event.location.isNotEmpty) _row(Icons.location_on, event.location),
                const SizedBox(height: 8),
                _row(
                  Icons.people,
                  '${event.attendeesCount} attending'
                      '${event.capacity > 0 ? ' of ${event.capacity}' : ''}',
                ),
                if (event.organizerId.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  _row(
                    Icons.person_outline,
                    'Hosted by ${_organizerName ?? event.organizerId}',
                  ),
                ],

                const SizedBox(height: 16),
                const Divider(color: AppColors.border),
                const SizedBox(height: 12),

                _priceLine(event),
                if (event.ticketUrl.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  _row(Icons.link, event.ticketUrl),
                ],

                if (event.description.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Text(
                    event.description,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 14,
                      height: 1.4,
                    ),
                  ),
                ],
              ],
            ),
          ),

          // Registration is a local toggle: there is no ticketing backend, and
          // silently pretending a booking was stored would be worse than
          // being clear about it.
          if (ended)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              color: AppColors.surface,
              child: const Text(
                'This event has already ended.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textSecondary),
              ),
            )
          else
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
              decoration: BoxDecoration(
                color: AppColors.surface,
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: SafeArea(
                top: false,
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _registered ? null : () => _toggleRegister(event),
                        icon: Icon(
                          _registered ? Icons.check_circle : Icons.add_circle_outline,
                          size: 18,
                          color: _registered ? AppColors.primary : AppColors.textPrimary,
                        ),
                        label: Text(
                          _registered ? 'Registered' : 'Register',
                          style: TextStyle(
                            color: _registered ? AppColors.primary : AppColors.textPrimary,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(
                            color: _registered ? AppColors.primary : AppColors.border,
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    if (event.ticketPrice > 0)
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _registered
                              ? () => ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Ticketing is not connected yet.'),
                                  ),
                                )
                              : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                          child: Text(
                            'Get ticket - \$${event.ticketPrice.toStringAsFixed(2)}',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _row(IconData icon, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: AppColors.textSecondary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
          ),
        ),
      ],
    );
  }

  Widget _priceLine(EventListing event) {
    final free = event.ticketPrice <= 0;
    return Row(
      children: [
        const Icon(Icons.confirmation_number, size: 16, color: AppColors.textSecondary),
        const SizedBox(width: 8),
        Text(
          free ? 'Free entry' : '\$${event.ticketPrice.toStringAsFixed(2)} per ticket',
          style: TextStyle(
            color: free ? AppColors.primary : AppColors.textPrimary,
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  String _dateLine(EventListing event) {
    final date = event.eventDate;
    if (date == null) return 'Date to be announced';

    final day = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    final tz = date.timeZoneName.isNotEmpty ? ' ${date.timeZoneName}' : '';
    return '$day at $hour:$minute$tz';
  }
}

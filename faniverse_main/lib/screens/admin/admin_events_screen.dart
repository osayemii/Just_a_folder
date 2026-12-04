import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/constants/app_colors.dart';
import '../../models/user_listing.dart';
import '../../services/admin_service.dart';
import '../../services/cloudinary_service.dart';
import '../../services/cloudinary_config.dart';
import '../../widgets/feature_list_screen.dart';
import 'admin_forms.dart';

/// Moderation over every event, including the seeded listings.
///
/// Mirrors `AdminProductsScreen`: the seeded events have no `organizerId`, so
/// the owner-scoped delete in `CatalogService` could never reach them.
class AdminEventsScreen extends StatefulWidget {
  const AdminEventsScreen({super.key});

  @override
  State<AdminEventsScreen> createState() => _AdminEventsScreenState();
}

class _AdminEventsScreenState extends State<AdminEventsScreen> {
  final AdminService _admin = AdminService();
  final CloudinaryService _cloudinary = cloudinaryService;
  final ImagePicker _imagePicker = ImagePicker();

  XFile? _newEventImage;
  Uint8List? _newEventImageBytes;
  bool _isUploading = false;

  @override
  Widget build(BuildContext context) {
    return FeatureListScreen<EventListing>(
      title: 'Events',
      itemsStream: _admin.watchAllEvents(),
      emptyHint: 'No events yet.',
      getTitle: (e) => e.title,
      getSubtitle: (e) => [
            if (e.eventDate != null) _date(e.eventDate!),
            if (e.location.isNotEmpty) e.location,
            if (e.category.isNotEmpty) e.category,
            e.organizerId.isEmpty ? 'seeded' : 'host ${e.organizerId.substring(0, 4)}',
            e.status,
          ].join('  ·  '),
      buildLeading: (e) => CircleAvatar(
        backgroundColor: AppColors.surface,
        child: const Icon(Icons.event_outlined, color: AppColors.primaryLight, size: 20),
      ),
      canAdd: false,
      canEdit: (_) => true,
      canDelete: (_) => true,
      onEdit: _editEvent,
      onDelete: _deleteEvent,
    );
  }

  Future<String?> _uploadImage(XFile file) async {
    try {
      final result = await _cloudinary.uploadFile(
        file: file,
        kind: MediaKind.image,
        folder: 'faniverse/events',
      );
      if (result.isSuccess) {
        return result.data?.url;
      }
      return null;
    } catch (e) {
      debugPrint('Image upload error: $e');
      return null;
    }
  }

  Future<void> _editEvent(EventListing event) async {
    _newEventImage = null;
    _newEventImageBytes = null;
    _isUploading = false;

    final values = await showAdminFormDialog(
      context,
      title: 'Edit event',
      fields: [
        AdminFormField(key: 'title', label: 'Title', initialValue: event.title),
        AdminFormField(
          key: 'description',
          label: 'Description',
          initialValue: event.description,
          maxLines: 3,
        ),
        AdminFormField(
          key: 'location',
          label: 'Location',
          initialValue: event.location,
        ),
        AdminFormField(
          key: 'status',
          label: 'Status',
          initialValue: event.status,
          // A free-text field rather than a dropdown, so an unusual status
          // already in the data is not silently rewritten to the first option.
          hint: 'upcoming, ongoing, ended, cancelled',
          validator: (value) => value.isEmpty ? 'A status is required' : null,
        ),
      ],
      customBuilder: (context, formKey) => Column(
        children: [
          const SizedBox(height: 16),
          const Text('Event Image', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          GestureDetector(
            onTap: () async {
              final pickedFile = await _imagePicker.pickImage(source: ImageSource.gallery);
              if (pickedFile != null) {
                final bytes = await pickedFile.readAsBytes();
                if (!mounted) return;
                setState(() {
                  _newEventImage = pickedFile;
                  _newEventImageBytes = bytes;
                });
              }
            },
            child: Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.border),
              ),
              child: _isUploading
                  ? const Center(child: CircularProgressIndicator())
                  : _newEventImageBytes != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.memory(_newEventImageBytes!, fit: BoxFit.cover),
                        )
                      : event.imageUrl.isNotEmpty
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.network(event.imageUrl, fit: BoxFit.cover),
                            )
                          : const Icon(Icons.add_photo_alternate, color: AppColors.textSecondary),
            ),
          ),
          if (_newEventImage != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                _newEventImage!.name,
                style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
        ],
      ),
    );
    if (values == null || !mounted) return;

    setState(() => _isUploading = true);

    String? imageUrl = event.imageUrl.isNotEmpty ? event.imageUrl : null;
    if (_newEventImage != null) {
      imageUrl = await _uploadImage(_newEventImage!);
    }

    setState(() => _isUploading = false);

    final result = await _admin.updateEventFields(
      eventId: event.id,
      title: values['title']!,
      description: values['description']!,
      location: values['location']!,
      status: values['status']!.toLowerCase(),
      imageUrl: imageUrl,
    );
    if (!mounted) return;
    showAdminResult(context, result, success: 'Event updated');
  }

  Future<void> _deleteEvent(EventListing event) async {
    final result = await _admin.deleteEvent(event.id);
    if (!mounted) return;
    showAdminResult(context, result, success: 'Event removed');
  }

  static String _date(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }
}

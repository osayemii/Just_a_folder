import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/categories.dart';
import '../../models/category.dart' as cat;
import '../../services/admin_service.dart';
import '../../services/category_service.dart';
import '../../services/cloudinary_service.dart';
import '../../services/cloudinary_config.dart';
import '../../widgets/feature_list_screen.dart';
import 'admin_forms.dart';

/// Add, rename and remove fandom categories.
class AdminCategoriesScreen extends StatefulWidget {
  const AdminCategoriesScreen({super.key});

  @override
  State<AdminCategoriesScreen> createState() => _AdminCategoriesScreenState();
}

class _AdminCategoriesScreenState extends State<AdminCategoriesScreen> {
  final CategoryService _categories = CategoryService();
  final AdminService _admin = AdminService();
  final ImagePicker _imagePicker = ImagePicker();
  final CloudinaryService _cloudinary = cloudinaryService;

  XFile? _newCategoryImage;
  Uint8List? _newCategoryImageBytes;
  bool _isUploading = false;

  @override
  Widget build(BuildContext context) {
    return FeatureListScreen<cat.Category>(
      title: 'Categories',
      itemsStream: _categories.watchAllCategories(),
      emptyHint: 'No categories yet.',
      getTitle: (c) => c.label,
      getSubtitle: (c) => c.isCustom ? c.name : '${c.name}  ·  built in',
      buildLeading: (c) => _buildCategoryAvatar(c),
      canAdd: true,
      canEdit: (c) => c.isCustom,
      canDelete: (c) => c.isCustom,
      onAdd: _addCategory,
      onEdit: _editCategory,
      onDelete: _deleteCategory,
    );
  }

  Widget _buildCategoryAvatar(cat.Category category) {
    if (category.artAsset != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Image.asset(
          category.artAsset!,
          fit: BoxFit.cover,
          width: 40,
          height: 40,
          errorBuilder: (_, __, ___) => CircleAvatar(
            backgroundColor: AppColors.surface,
            child: Text(category.icon, style: const TextStyle(fontSize: 18)),
          ),
        ),
      );
    }
    
    if (category.imageUrl != null && category.imageUrl!.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Image.network(
          category.imageUrl!,
          fit: BoxFit.cover,
          width: 40,
          height: 40,
          errorBuilder: (_, __, ___) => CircleAvatar(
            backgroundColor: AppColors.surface,
            child: Text(category.icon, style: const TextStyle(fontSize: 18)),
          ),
        ),
      );
    }
    
    return CircleAvatar(
      backgroundColor: AppColors.surface,
      child: Text(category.icon, style: const TextStyle(fontSize: 18)),
    );
  }

  Future<String?> _uploadImage(XFile file) async {
    try {
      final result = await _cloudinary.uploadFile(
        file: file,
        kind: MediaKind.image,
        folder: 'faniverse/categories',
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

  Future<void> _addCategory() async {
    _newCategoryImage = null;
    _newCategoryImageBytes = null;
    _isUploading = false;

    final values = await showAdminFormDialog(
      context,
      title: 'Add category',
      submitLabel: 'Add',
      fields: const [
        AdminFormField(
          key: 'name',
          label: 'Name',
          hint: 'k-pop',
          validator: _validateName,
        ),
      ],
      customBuilder: (context, formKey) => Column(
        children: [
          const SizedBox(height: 16),
          const Text('Category Image', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          GestureDetector(
            onTap: () async {
              final pickedFile = await _imagePicker.pickImage(source: ImageSource.gallery);
              if (pickedFile != null) {
                final bytes = await pickedFile.readAsBytes();
                if (!mounted) return;
                setState(() {
                  _newCategoryImage = pickedFile;
                  _newCategoryImageBytes = bytes;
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
                  : _newCategoryImageBytes != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.memory(_newCategoryImageBytes!, fit: BoxFit.cover),
                        )
                      : const SizedBox.shrink(),
            ),
          ),
          if (_newCategoryImage != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                'Image: ${_newCategoryImage!.name}',
                style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, fontWeight: FontWeight.w500),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
              ),
            ),
        ],
      ),
    );
    if (values == null || !mounted) return;

    setState(() => _isUploading = true);

    String? imageUrl;
    if (_newCategoryImage != null) {
      imageUrl = await _uploadImage(_newCategoryImage!);
    }

    setState(() => _isUploading = false);

    final result = await _admin.addCategory(
      cat.Category(
        id: '',
        name: values['name']!,
        label: AppCategories.label(values['name']!),
        icon: '📌',
        imageUrl: imageUrl,
        isCustom: true,
      ),
    );
    if (!mounted) return;
    showAdminResult(context, result, success: 'Category added');
  }

  Future<void> _editCategory(cat.Category category) async {
    _newCategoryImage = null;
    _newCategoryImageBytes = null;
    _isUploading = false;
    
    final values = await showAdminFormDialog(
      context,
      title: 'Edit category',
      fields: [
        AdminFormField(
          key: 'name',
          label: 'Name',
          initialValue: category.name,
          validator: _validateName,
        ),
      ],
      customBuilder: (context, formKey) => Column(
        children: [
          const SizedBox(height: 16),
          const Text('Category Image', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          GestureDetector(
            onTap: () async {
              final pickedFile = await _imagePicker.pickImage(source: ImageSource.gallery);
              if (pickedFile != null) {
                final bytes = await pickedFile.readAsBytes();
                if (!mounted) return;
                setState(() {
                  _newCategoryImage = pickedFile;
                  _newCategoryImageBytes = bytes;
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
                  : _newCategoryImage != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: _newCategoryImageBytes != null
                              ? Image.memory(_newCategoryImageBytes!, fit: BoxFit.cover)
                              : const SizedBox.shrink(),
                        )
                      : category.imageUrl != null && category.imageUrl!.isNotEmpty
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.network(category.imageUrl!, fit: BoxFit.cover),
                            )
                          : const Icon(Icons.add_photo_alternate, color: AppColors.textSecondary),
            ),
          ),
          if (_newCategoryImage != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                _newCategoryImage!.name,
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

    String? imageUrl = category.imageUrl;
    if (_newCategoryImage != null) {
      imageUrl = await _uploadImage(_newCategoryImage!);
    }

    setState(() => _isUploading = false);

    final result = await _admin.updateCategory(
      category.copyWith(
        name: values['name']!,
        imageUrl: imageUrl,
      ),
    );
    if (!mounted) return;
    showAdminResult(context, result, success: 'Category updated');
  }

  Future<void> _deleteCategory(cat.Category category) async {
    final result = await _admin.deleteCategory(category.id);
    if (!mounted) return;
    showAdminResult(context, result, success: 'Category removed');
  }

  static String? _validateName(String value) {
    if (value.trim().isEmpty) return 'A category needs a name';
    if (!CategoryService.isValidSlug(AppCategories.normalize(value))) {
      return 'Use lowercase letters, numbers and single dashes (e.g. k-pop)';
    }
    if (AppCategories.isValid(value)) return 'That category already exists';
    return null;
  }
}

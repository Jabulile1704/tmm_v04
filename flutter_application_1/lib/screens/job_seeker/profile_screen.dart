import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:go_router/go_router.dart';
import '../../providers/auth_provider.dart';
import '../../services/storage_service.dart';
import '../../utils/app_colors.dart';
import '../../widgets/brand_widgets.dart';
import '../../widgets/change_password_dialog.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _bioController = TextEditingController();
  final _skillsController = TextEditingController();
  final _workExperienceController = TextEditingController();
  final _educationController = TextEditingController();

  bool _isEditing = true;
  bool _isSaving = false;
  File? _imageFile;
  File? _documentFile;
  String? _documentName;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  void _loadUserData() {
    final user = Provider.of<AuthProvider>(context, listen: false).currentUser;
    if (user != null) {
      _fullNameController.text = user.fullName;
      _phoneController.text = user.phoneNumber;
      _bioController.text = user.bio ?? '';
      _skillsController.text = user.skills?.join(', ') ?? '';
      _workExperienceController.text = user.workExperience ?? '';
      _educationController.text = user.education ?? '';
    }
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _phoneController.dispose();
    _bioController.dispose();
    _skillsController.dispose();
    _workExperienceController.dispose();
    _educationController.dispose();
    super.dispose();
  }

  // Pick and crop image using StorageService
  Future<void> _pickAndCropImage() async {
    try {
      final file = await StorageService.pickAndCropProfilePicture(context);

      if (file != null) {
        debugPrint('✅ Image selected: ${file.path}');
        debugPrint('✅ File exists: ${await file.exists()}');
        debugPrint('✅ File size: ${await file.length()} bytes');

        setState(() {
          _imageFile = file;
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('✅ Profile picture selected! Save to upload.'),
              backgroundColor: AppColors.success,
              duration: Duration(seconds: 2),
            ),
          );
        }
      } else {
        debugPrint('❌ No image selected or cropping cancelled');
      }
    } catch (e) {
      debugPrint('❌ Error picking image: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error selecting image: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  Future<void> _pickDocument() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
    );

    if (result != null && result.files.single.path != null) {
      setState(() {
        _documentFile = File(result.files.single.path!);
        _documentName = result.files.single.name;
      });
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    String? profilePictureUrl;
    String? documentUrl;

    // Upload profile picture if changed
    if (_imageFile != null && authProvider.currentUser != null) {
      profilePictureUrl = await StorageService.uploadProfilePicture(
        authProvider.currentUser!.id,
        _imageFile!,
      );

      if (profilePictureUrl == null) {
        setState(() => _isSaving = false);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Failed to upload profile picture'),
              backgroundColor: AppColors.error,
            ),
          );
        }
        return;
      }
    }

    // Upload document if selected
    if (_documentFile != null && authProvider.currentUser != null) {
      documentUrl = await StorageService.uploadDocument(
        authProvider.currentUser!.id,
        _documentFile!,
        _documentName ?? 'document',
      );
    }

    final skills = _skillsController.text
        .split(',')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    final error = await authProvider.updateProfile(
      fullName: _fullNameController.text.trim(),
      phoneNumber: _phoneController.text.trim(),
      bio: _bioController.text.trim().isNotEmpty
          ? _bioController.text.trim()
          : null,
      skills: skills.isNotEmpty ? skills : null,
      workExperience: _workExperienceController.text.trim().isNotEmpty
          ? _workExperienceController.text.trim()
          : null,
      education: _educationController.text.trim().isNotEmpty
          ? _educationController.text.trim()
          : null,
      profilePictureUrl: profilePictureUrl,
      documentUrl: documentUrl,
    );

    setState(() => _isSaving = false);

    if (error == null) {
      setState(() {
        _isEditing = false;
        _imageFile =
            null; // Clear the selected image file after successful upload
        _documentFile = null; // Clear document file as well
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profile updated successfully!'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  String _formatDate(String isoDate) {
    try {
      final date = DateTime.parse(isoDate);
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return 'Unknown date';
    }
  }

  Future<void> _viewDocument(String url) async {
    if (url.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Document URL is invalid'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    try {
      final uri = Uri.parse(url);

      // Try to launch the URL directly
      // Firebase Storage URLs are HTTPS URLs that should open in browsers
      // which can then trigger the appropriate native app
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );

      if (!launched && mounted) {
        // If external application fails, try with platform default
        // This will open in browser which can trigger native apps
        final browserLaunched = await launchUrl(
          uri,
          mode: LaunchMode.platformDefault,
        );

        if (!browserLaunched && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                  'Unable to open document. Please check your internet connection.'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error opening document: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  Future<void> _deleteDocument(String url, String fileName) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Document'),
        content: Text('Are you sure you want to delete "$fileName"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);

      // Delete from Storage
      await StorageService.deleteFile(url);

      // Remove from user's documents array in Firestore
      final currentDocs = authProvider.currentUser?.documents ?? [];
      final updatedDocs =
          currentDocs.where((doc) => doc['url'] != url).toList();

      // Update the documents field directly in Firestore
      await FirebaseFirestore.instance
          .collection('users')
          .doc(authProvider.currentUser!.id)
          .update({'documents': updatedDocs});

      // Reload user data
      await authProvider.reloadUser();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Document deleted successfully'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error deleting document: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  // Handle back button press
  Future<bool> _onWillPop() async {
    if (_isEditing) {
      final shouldDiscard = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Discard Changes?'),
          content: const Text(
              'You have unsaved changes. Do you want to discard them?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
              onPressed: () {
                Navigator.of(dialogContext).pop(true);
              },
              child: const Text('Discard'),
            ),
          ],
        ),
      );
      return shouldDiscard ?? false;
    }
    return true;
  }

  void _handleBack() async {
    final shouldPop = await _onWillPop();
    if (shouldPop && mounted) {
      // Check if we can pop, if not use go_router to navigate back
      if (Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      } else {
        final authProvider = Provider.of<AuthProvider>(context, listen: false);
        final route =
            authProvider.userType == 'job_seeker' ? '/home' : '/employer-home';
        context.go(route);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_isEditing,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        _handleBack();
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          leading: IconButton(
            tooltip: 'Back',
            icon: const Icon(CupertinoIcons.back),
            onPressed: _handleBack,
          ),
          title: const Text('Edit Profile'),
          actions: [
            if (!_isEditing)
              IconButton(
                tooltip: 'Edit',
                icon: const Icon(CupertinoIcons.pencil),
                onPressed: () => setState(() => _isEditing = true),
              ),
            if (_isEditing)
              TextButton(
                onPressed: () {
                  setState(() => _isEditing = false);
                  _loadUserData();
                },
                child: const Text('Cancel'),
              ),
            const SizedBox(width: 8),
          ],
        ),
        body: Consumer<AuthProvider>(
          builder: (context, authProvider, child) {
            final user = authProvider.currentUser;
            if (user == null) {
              return const Center(child: Text('No user data'));
            }

            final hasNetworkImage = user.profilePictureUrl != null &&
                user.profilePictureUrl!.isNotEmpty;
            final documents = user.documents;

            return Form(
              key: _formKey,
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Stack(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                colors: [AppColors.primary, AppColors.lime],
                              ),
                            ),
                            child: CircleAvatar(
                              radius: 58,
                              backgroundColor: AppColors.surface,
                              child: CircleAvatar(
                                key: ValueKey(_imageFile?.path ??
                                    user.profilePictureUrl ??
                                    'no-image'),
                                radius: 54,
                                backgroundColor: AppColors.primarySoft,
                                backgroundImage: _imageFile != null
                                    ? FileImage(_imageFile!) as ImageProvider
                                    : (hasNetworkImage
                                        ? NetworkImage(user.profilePictureUrl!)
                                        : null),
                                child: _imageFile == null && !hasNetworkImage
                                    ? Text(
                                        user.fullName.isNotEmpty
                                            ? user.fullName[0].toUpperCase()
                                            : 'U',
                                        style: const TextStyle(
                                          fontSize: 40,
                                          color: AppColors.primary,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      )
                                    : null,
                              ),
                            ),
                          ),
                          if (_isEditing)
                            Positioned(
                              bottom: 2,
                              right: 2,
                              child: Material(
                                color: AppColors.primary,
                                shape: const CircleBorder(
                                  side: BorderSide(
                                    color: AppColors.surface,
                                    width: 3,
                                  ),
                                ),
                                child: IconButton(
                                  tooltip: 'Change profile picture',
                                  icon: const Icon(
                                    CupertinoIcons.camera_fill,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                  onPressed: _pickAndCropImage,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    _section(
                      'Personal details',
                      [
                        TextFormField(
                          controller: _fullNameController,
                          enabled: _isEditing,
                          decoration: _fieldDecoration(
                            'Full name',
                            CupertinoIcons.person,
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter your full name';
                            }
                            return null;
                          },
                        ),
                        TextFormField(
                          controller: _phoneController,
                          enabled: _isEditing,
                          keyboardType: TextInputType.phone,
                          decoration: _fieldDecoration(
                            'Phone number',
                            CupertinoIcons.phone,
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter your phone number';
                            }
                            return null;
                          },
                        ),
                      ],
                    ),
                    _section(
                      'About you',
                      [
                        TextFormField(
                          controller: _bioController,
                          enabled: _isEditing,
                          maxLines: 3,
                          decoration: _fieldDecoration(
                            'Bio',
                            CupertinoIcons.info,
                            hint: 'Tell us about yourself...',
                          ),
                        ),
                        TextFormField(
                          controller: _skillsController,
                          enabled: _isEditing,
                          decoration: _fieldDecoration(
                            'Skills',
                            CupertinoIcons.star,
                            hint: 'Customer service, Excel (comma separated)',
                          ),
                        ),
                      ],
                    ),
                    _section(
                      'Experience',
                      [
                        TextFormField(
                          controller: _workExperienceController,
                          enabled: _isEditing,
                          maxLines: 4,
                          decoration: _fieldDecoration(
                            'Work experience',
                            CupertinoIcons.briefcase,
                            hint: 'Describe your work experience...',
                          ),
                        ),
                        TextFormField(
                          controller: _educationController,
                          enabled: _isEditing,
                          maxLines: 3,
                          decoration: _fieldDecoration(
                            'Education',
                            CupertinoIcons.book,
                            hint: 'Describe your education...',
                          ),
                        ),
                      ],
                    ),
                    if (_isEditing ||
                        (documents != null && documents.isNotEmpty))
                      _section(
                        'Documents',
                        [
                          if (_isEditing)
                            Row(
                              children: [
                                OutlinedButton.icon(
                                  onPressed: _pickDocument,
                                  icon: const Icon(
                                    CupertinoIcons.cloud_upload,
                                    size: 18,
                                  ),
                                  label: const Text('Choose file'),
                                  style: OutlinedButton.styleFrom(
                                    minimumSize: const Size(0, 44),
                                    textStyle: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    _documentName ?? 'CV or resume (PDF, JPG, PNG)',
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          if (documents != null)
                            ...documents.map((doc) {
                              final fileName = doc['name'] ?? 'Document';
                              final fileUrl = doc['url'] ?? '';
                              final uploadedAt = doc['uploadedAt'] ?? '';

                              return Row(
                                children: [
                                  Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      color: AppColors.primarySoft,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: const Icon(
                                      CupertinoIcons.doc_fill,
                                      color: AppColors.primary,
                                      size: 20,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          fileName,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                        if (uploadedAt.isNotEmpty)
                                          Text(
                                            'Uploaded ${_formatDate(uploadedAt)}',
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: AppColors.textSecondary,
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: 'View document',
                                    icon: const Icon(CupertinoIcons.eye),
                                    color: AppColors.primary,
                                    onPressed: () => _viewDocument(fileUrl),
                                  ),
                                  if (_isEditing)
                                    IconButton(
                                      tooltip: 'Delete document',
                                      icon: const Icon(CupertinoIcons.trash),
                                      color: AppColors.error,
                                      onPressed: () =>
                                          _deleteDocument(fileUrl, fileName),
                                    ),
                                ],
                              );
                            }),
                        ],
                      ),
                    const SizedBox(height: 8),
                    if (_isEditing) ...[
                      PrimaryButton(
                        label: 'Save Changes',
                        isLoading: _isSaving,
                        onPressed: _saveProfile,
                      ),
                      const SizedBox(height: 12),
                    ],
                    SizedBox(
                      height: 52,
                      child: OutlinedButton.icon(
                        onPressed: () {
                          showChangePasswordDialog(context);
                        },
                        icon: const Icon(CupertinoIcons.lock, size: 20),
                        label: const Text('Change Password'),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  InputDecoration _fieldDecoration(String label, IconData icon, {String? hint}) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: Icon(icon),
      fillColor: _isEditing ? AppColors.surface : AppColors.background,
    );
  }

  /// White card with a heading that groups related fields.
  Widget _section(String title, List<Widget> children) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: BrandCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            for (final child in children) ...[
              const SizedBox(height: 14),
              child,
            ],
          ],
        ),
      ),
    );
  }
}

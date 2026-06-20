import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/common/glass_background.dart';
import '../../widgets/neumorphic/neumorphic_avatar.dart';
import '../../widgets/neumorphic/neumorphic_button.dart';
import '../../widgets/neumorphic/neumorphic_input.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _nameController = TextEditingController();
  final _picker = ImagePicker();
  File? _photoFile;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().currentUser;
    _nameController.text = user?.displayName ?? '';
  }

  Future<void> _pickPhoto() async {
    final image = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 800,
      maxHeight: 800,
      imageQuality: 85,
    );
    if (image != null) {
      setState(() => _photoFile = File(image.path));
    }
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;

    setState(() => _isSaving = true);
    await context.read<AuthProvider>().updateProfile(
          displayName: name,
          photoFile: _photoFile,
        );
    if (mounted) {
      setState(() => _isSaving = false);
      Navigator.pop(context);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;

    return GlassScaffold(
      appBar: AppBar(title: const Text('Edit Profile')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              GestureDetector(
                onTap: _pickPhoto,
                child: NeumorphicAvatar(
                  size: 100,
                  imageUrl: _photoFile == null ? user?.photoUrl : null,
                  imageFile:
                      _photoFile != null ? FileImage(_photoFile!) : null,
                ),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: _pickPhoto,
                child: const Text(
                  'Change photo',
                  style: TextStyle(color: AppColors.accent),
                ),
              ),
              const SizedBox(height: 24),
              NeumorphicInput(
                controller: _nameController,
                hintText: 'Display name',
                textCapitalization: TextCapitalization.words,
              ),
              const Spacer(),
              NeumorphicTextButton(
                label: _isSaving ? 'Saving...' : 'Save Changes',
                onPressed: _isSaving ? null : _save,
                expanded: true,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

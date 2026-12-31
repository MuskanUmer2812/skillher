import 'package:flutter/material.dart';

import '../models/provider_models.dart';
import '../services/provider_controller.dart';
import '../services/provider_repository.dart';
import '../widgets/provider_common_widgets.dart';
import '../widgets/provider_theme.dart';

/// 2. Service Provider Profile & Portfolio screen.
/// Supports editing profile (`serviceProviders`), Firebase Storage image previews,
/// skill tags, dynamic completion %, and add/view/delete portfolio items.
class ProviderProfileScreen extends StatefulWidget {
  const ProviderProfileScreen({
    super.key,
    required this.controller,
  });

  final ServiceProviderController controller;

  @override
  State<ProviderProfileScreen> createState() => _ProviderProfileScreenState();
}

class _ProviderProfileScreenState extends State<ProviderProfileScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _cityCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _bioCtrl;

  List<String> _selectedSkills = <String>[];
  ProviderImageRef? _selectedAvatar;
  bool _syncedOnce = false;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController();
    _cityCtrl = TextEditingController();
    _phoneCtrl = TextEditingController();
    _bioCtrl = TextEditingController();
    _syncFromProfile();
  }

  void _syncFromProfile() {
    final profile = widget.controller.profile;
    if (profile == null || _syncedOnce) return;
    _nameCtrl.text = profile.fullName;
    _cityCtrl.text = profile.city;
    _phoneCtrl.text = profile.phone;
    _bioCtrl.text = profile.bio;
    _selectedSkills = List<String>.from(profile.skills);
    _selectedAvatar = profile.profileImage;
    _syncedOnce = true;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _cityCtrl.dispose();
    _phoneCtrl.dispose();
    _bioCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickProfilePhoto() async {
    final profile = widget.controller.profile;
    if (profile == null) return;
    final picked = await showProviderImagePickerDialog(
      context: context,
      title: 'Update Profile Photo',
      storagePath:
          FirebaseProviderSchema.avatarStoragePath(profile.providerId),
      current: _selectedAvatar,
    );
    if (!mounted || picked == null) return;
    setState(() => _selectedAvatar = picked);
  }

  Future<void> _saveProfile() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_selectedSkills.isEmpty) {
      showProviderSnackBar(
        context,
        message: 'Please select at least one skill category.',
        isError: true,
      );
      return;
    }

    final result = await widget.controller.saveProfileDetails(
      fullName: _nameCtrl.text,
      city: _cityCtrl.text,
      phone: _phoneCtrl.text,
      bio: _bioCtrl.text,
      skills: _selectedSkills,
      profileImage: _selectedAvatar,
    );
    if (!mounted) return;
    showProviderSnackBar(
      context,
      message: result.message,
      isError: !result.ok,
    );
  }

  Future<void> _showAddPortfolioDialog() async {
    final profile = widget.controller.profile;
    if (profile == null) return;

    final draft = await showDialog<
        ({
          String title,
          String description,
          String category,
          ProviderImageRef image,
        })>(
      context: context,
      builder: (_) => _AddPortfolioDialog(providerId: profile.providerId),
    );

    if (draft == null || !mounted) return;
    final result = await widget.controller.addPortfolioWork(
      title: draft.title,
      description: draft.description,
      category: draft.category,
      image: draft.image,
    );
    if (!mounted) return;
    showProviderSnackBar(
      context,
      message: result.message,
      isError: !result.ok,
    );
  }

  Future<void> _viewPortfolioItem(PortfolioWorkItem item) async {
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          item.title,
          style: const TextStyle(
            color: ProviderTheme.ink,
            fontSize: 17,
            fontWeight: FontWeight.w800,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ProviderImageThumbnail(image: item.image, height: 150),
            const SizedBox(height: 12),
            Text(
              item.category,
              style: const TextStyle(
                color: ProviderTheme.berry,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              item.description,
              style: const TextStyle(
                color: ProviderTheme.ink,
                fontSize: 13.5,
                height: 1.45,
              ),
            ),
          ],
        ),
        actions: [
          TextButton.icon(
            onPressed: () async {
              Navigator.of(ctx).pop();
              await _deletePortfolioItem(item);
            },
            icon: const Icon(Icons.delete_outline, color: ProviderTheme.crimson),
            label: const Text(
              'Delete',
              style: TextStyle(color: ProviderTheme.crimson),
            ),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(),
            style: FilledButton.styleFrom(backgroundColor: ProviderTheme.berry),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _deletePortfolioItem(PortfolioWorkItem item) async {
    final res = await widget.controller.removePortfolioWork(item.id);
    if (!mounted) return;
    showProviderSnackBar(context, message: res.message, isError: !res.ok);
  }

  @override
  Widget build(BuildContext context) {
    _syncFromProfile();
    final profile = widget.controller.profile;
    if (profile == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final completion = profile.completionPercentage;
    final avatarUrl = _selectedAvatar?.imageUrl;

    return ProviderResponsiveBody(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 780;
          return ListView(
            padding: EdgeInsets.fromLTRB(
              isWide ? 24 : 16,
              16,
              isWide ? 24 : 16,
              28,
            ),
            children: [
              // Profile Completion Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: ProviderTheme.cardDecoration(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Profile Completion',
                          style: TextStyle(
                            color: ProviderTheme.ink,
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          '$completion%',
                          style: const TextStyle(
                            color: ProviderTheme.berry,
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: completion / 100,
                        minHeight: 8,
                        backgroundColor: ProviderTheme.roseTint,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          ProviderTheme.berry,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      completion == 100
                          ? 'Your Service Provider profile is 100% complete and client-ready!'
                          : 'Complete your photo, bio, skills & portfolio to boost customer trust.',
                      style: const TextStyle(
                        color: ProviderTheme.muted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Profile Form Card
              Container(
                padding: const EdgeInsets.all(18),
                decoration: ProviderTheme.cardDecoration(radius: 20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 34,
                            backgroundColor: ProviderTheme.roseTint,
                            backgroundImage:
                                (avatarUrl != null && avatarUrl.isNotEmpty)
                                    ? NetworkImage(avatarUrl)
                                    : null,
                            child: (avatarUrl == null || avatarUrl.isEmpty)
                                ? Text(
                                    profile.initials,
                                    style: const TextStyle(
                                      color: ProviderTheme.berry,
                                      fontSize: 22,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  )
                                : null,
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  profile.fullName,
                                  style: const TextStyle(
                                    color: ProviderTheme.ink,
                                    fontSize: 17,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  _selectedAvatar?.label ?? 'Profile picture',
                                  style: const TextStyle(
                                    color: ProviderTheme.muted,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          OutlinedButton.icon(
                            onPressed: _pickProfilePhoto,
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(0, 40),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
                            ),
                            icon: const Icon(Icons.photo_camera_outlined, size: 17),
                            label: const Text('Photo'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _nameCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Full Name *',
                          prefixIcon: Icon(Icons.person_outline),
                        ),
                        validator: (v) => (v == null || v.trim().length < 2)
                            ? 'Enter your full name (min 2 chars)'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _cityCtrl,
                              decoration: const InputDecoration(
                                labelText: 'City *',
                                prefixIcon: Icon(Icons.location_city_outlined),
                              ),
                              validator: (v) => (v == null || v.trim().length < 2)
                                  ? 'Enter city'
                                  : null,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextFormField(
                              controller: _phoneCtrl,
                              keyboardType: TextInputType.phone,
                              decoration: const InputDecoration(
                                labelText: 'Phone *',
                                prefixIcon: Icon(Icons.phone_outlined),
                              ),
                              validator: (v) {
                                final digits = (v ?? '')
                                    .replaceAll(RegExp(r'[^0-9]'), '');
                                if (digits.length < 10) {
                                  return 'Enter valid phone';
                                }
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _bioCtrl,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: 'Bio *',
                          prefixIcon: Icon(Icons.notes_outlined),
                        ),
                        validator: (v) {
                          if (v == null || v.trim().length < 10) {
                            return 'Enter a short bio (min 10 chars)';
                          }
                          if (!ProviderSkillCategories.isAllowedText(v)) {
                            return 'Cooking / recipe skills are excluded.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'SKILLS & CATEGORIES *',
                        style: TextStyle(
                          color: ProviderTheme.ink,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.6,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: ProviderSkillCategories.all.map((skill) {
                          final selected = _selectedSkills.contains(skill);
                          return FilterChip(
                            selected: selected,
                            label: Text(skill),
                            selectedColor: ProviderTheme.berry,
                            checkmarkColor: Colors.white,
                            labelStyle: TextStyle(
                              color: selected ? Colors.white : ProviderTheme.ink,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                            onSelected: (checked) {
                              setState(() {
                                if (checked) {
                                  _selectedSkills.add(skill);
                                } else {
                                  _selectedSkills.remove(skill);
                                }
                              });
                            },
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 16),
                      FilledButton.icon(
                        onPressed:
                            widget.controller.isBusy ? null : _saveProfile,
                        style: FilledButton.styleFrom(
                          backgroundColor: ProviderTheme.berry,
                          minimumSize: const Size(double.infinity, 48),
                        ),
                        icon: widget.controller.isBusy
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.save_outlined),
                        label: const Text('Save Profile'),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 22),

              // Portfolio Section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Portfolio (${profile.portfolio.length})',
                    style: const TextStyle(
                      color: ProviderTheme.ink,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  FilledButton.icon(
                    onPressed: widget.controller.isBusy
                        ? null
                        : _showAddPortfolioDialog,
                    style: FilledButton.styleFrom(
                      backgroundColor: ProviderTheme.orchid,
                      minimumSize: const Size(0, 40),
                    ),
                    icon: const Icon(Icons.add_photo_alternate_outlined, size: 18),
                    label: const Text('Add Work'),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              if (profile.portfolio.isEmpty)
                ProviderEmptyState(
                  icon: Icons.collections_outlined,
                  title: 'No portfolio images yet',
                  subtitle:
                      'Upload work photos with title and description so clients can verify your skill quality.',
                  actionLabel: 'Add Portfolio Work',
                  onAction: _showAddPortfolioDialog,
                )
              else
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: profile.portfolio.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: isWide ? 3 : 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: isWide ? 1.02 : 0.85,
                  ),
                  itemBuilder: (_, index) {
                    final item = profile.portfolio[index];
                    return InkWell(
                      onTap: () => _viewPortfolioItem(item),
                      borderRadius: BorderRadius.circular(18),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: ProviderTheme.cardDecoration(),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Stack(
                                children: [
                                  ProviderImageThumbnail(
                                    image: item.image,
                                    height: double.infinity,
                                  ),
                                  Positioned(
                                    top: 4,
                                    right: 4,
                                    child: CircleAvatar(
                                      radius: 14,
                                      backgroundColor:
                                          Colors.white.withValues(alpha: 0.9),
                                      child: IconButton(
                                        padding: EdgeInsets.zero,
                                        iconSize: 16,
                                        tooltip: 'Delete Portfolio',
                                        onPressed: () =>
                                            _deletePortfolioItem(item),
                                        icon: const Icon(
                                          Icons.delete_outline,
                                          color: ProviderTheme.crimson,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              item.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: ProviderTheme.ink,
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              item.description,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: ProviderTheme.muted,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
            ],
          );
        },
      ),
    );
  }
}

class _AddPortfolioDialog extends StatefulWidget {
  const _AddPortfolioDialog({required this.providerId});

  final String providerId;

  @override
  State<_AddPortfolioDialog> createState() => _AddPortfolioDialogState();
}

class _AddPortfolioDialogState extends State<_AddPortfolioDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _titleCtrl = TextEditingController();
  final TextEditingController _descCtrl = TextEditingController();

  late String _selectedCategory;
  late ProviderImageRef _selectedImage;

  @override
  void initState() {
    super.initState();
    _selectedCategory = ProviderSkillCategories.all.first;
    _selectedImage = ProviderImageRef(
      storagePath: FirebaseProviderSchema.portfolioStoragePath(
        widget.providerId,
        'new_item',
      ),
      label: 'Portfolio Showcase',
      colorValue: 0xFF3730A3,
      iconCodePoint: 0xe15c,
    );
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text(
        'Add Portfolio Work',
        style: TextStyle(
          color: ProviderTheme.ink,
          fontSize: 17,
          fontWeight: FontWeight.w800,
        ),
      ),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ProviderImageThumbnail(image: _selectedImage, height: 100),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () async {
                  final img = await showProviderImagePickerDialog(
                    context: context,
                    title: 'Select Portfolio Image',
                    storagePath: _selectedImage.storagePath,
                    current: _selectedImage,
                  );
                  if (img != null && mounted) {
                    setState(() => _selectedImage = img);
                  }
                },
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 40),
                ),
                icon: const Icon(Icons.photo_camera_outlined, size: 18),
                label: const Text('Choose / Change Image'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _titleCtrl,
                decoration: const InputDecoration(
                  labelText: 'Title *',
                  hintText: 'e.g. Velvet Shawl Embroidery',
                ),
                validator: (v) {
                  if (v == null || v.trim().length < 3) {
                    return 'Enter a title (at least 3 characters)';
                  }
                  if (!ProviderSkillCategories.isAllowedText(v)) {
                    return 'Cooking / recipe items are excluded.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                initialValue: _selectedCategory,
                decoration: const InputDecoration(labelText: 'Category *'),
                items: ProviderSkillCategories.all
                    .map(
                      (cat) => DropdownMenuItem<String>(
                        value: cat,
                        child: Text(cat),
                      ),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _selectedCategory = v);
                },
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _descCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Description *',
                  hintText: 'Describe the techniques, fabric, or tools used...',
                ),
                validator: (v) {
                  if (v == null || v.trim().length < 8) {
                    return 'Add a short description (min 8 characters)';
                  }
                  if (!ProviderSkillCategories.isAllowedText(v)) {
                    return 'Cooking / recipe content is excluded.';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            if (_formKey.currentState?.validate() ?? false) {
              Navigator.of(context).pop((
                title: _titleCtrl.text,
                description: _descCtrl.text,
                category: _selectedCategory,
                image: _selectedImage,
              ));
            }
          },
          style: FilledButton.styleFrom(backgroundColor: ProviderTheme.berry),
          child: const Text('Add Portfolio'),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';

import '../../core/theme/skillher_theme.dart';
import '../../widgets/skillher_scope.dart';
import '../home/models/home_models.dart';

/// WF-13 Create Service / Tutorial form aligned with Flowchart 1C & Page 14.
/// Validates category & title against the Cooking exclusion guard before submission.
class CreateListingPage extends StatefulWidget {
  const CreateListingPage({
    super.key,
    this.initialIsService = true,
  });

  final bool initialIsService;

  @override
  State<CreateListingPage> createState() => _CreateListingPageState();
}

class _CreateListingPageState extends State<CreateListingPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _priceOrDurationController =
      TextEditingController(text: '1800');
  final TextEditingController _descriptionController = TextEditingController();

  late bool _isService;
  String _selectedCategoryId = SkillHerHomeData.allowedCategories.first.id;
  String _deliveryMode = 'Home / Local';
  String _resourceType = 'Video';
  String _level = 'Beginner';
  bool _hasSelectedMedia = false;

  @override
  void initState() {
    super.initState();
    _isService = widget.initialIsService;
    if (!_isService) {
      _priceOrDurationController.text = '25 mins';
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _priceOrDurationController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _switchMode(bool serviceMode) {
    setState(() {
      _isService = serviceMode;
      _priceOrDurationController.text = serviceMode ? '1800' : '25 mins';
    });
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final state = SkillHerScope.of(context);
    final String? error;
    if (_isService) {
      final price = int.tryParse(_priceOrDurationController.text.trim()) ?? 1800;
      error = state.submitNewService(
        title: _titleController.text,
        categoryId: _selectedCategoryId,
        priceMinPkr: price,
        deliveryMode: _deliveryMode,
        description: _descriptionController.text,
      );
    } else {
      error = state.submitNewTutorial(
        title: _titleController.text,
        categoryId: _selectedCategoryId,
        durationLabel: _priceOrDurationController.text,
        resourceType: _resourceType,
        level: _level,
        description: _descriptionController.text,
      );
    }

    if (error != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(error)));
      return;
    }

    Navigator.of(context).pop(true);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text(
            'Submitted for Admin review (status: pending_review).',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.close, color: SkillHerTheme.navy),
        ),
        title: const Text(
          'Create Listing',
          style: TextStyle(
            color: SkillHerTheme.navy,
            fontSize: 17,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Service Listing vs Tutorial / Course switcher (WF-13 Page 14).
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: const Color(0xFFF3E8FF),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _ModeTab(
                      label: 'Service Listing',
                      selected: _isService,
                      onTap: () => _switchMode(true),
                    ),
                  ),
                  Expanded(
                    child: _ModeTab(
                      label: 'Tutorial / Course',
                      selected: !_isService,
                      onTap: () => _switchMode(false),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            InkWell(
              onTap: () => setState(() => _hasSelectedMedia = true),
              borderRadius: BorderRadius.circular(14),
              child: Container(
                height: 100,
                decoration: BoxDecoration(
                  color: _hasSelectedMedia
                      ? const Color(0xFFFCE7F3)
                      : SkillHerTheme.infoSurface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: _hasSelectedMedia
                        ? const Color(0xFFEC4899)
                        : SkillHerTheme.border,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      _hasSelectedMedia
                          ? Icons.check_circle_outline
                          : Icons.cloud_upload_outlined,
                      color: SkillHerTheme.teal,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _hasSelectedMedia
                          ? 'Media attached (cover_sample.jpg)'
                          : 'Upload Cover Image / Video',
                      style: const TextStyle(
                        color: SkillHerTheme.navy,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                    const Text(
                      'Saved to Firebase Storage (max 5 MB)',
                      style: TextStyle(
                        color: SkillHerTheme.textSecondary,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'TITLE',
              style: TextStyle(
                color: SkillHerTheme.navy,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            TextFormField(
              controller: _titleController,
              decoration: InputDecoration(
                hintText: _isService
                    ? 'e.g. Party & Bridal Stitching'
                    : 'e.g. Canva Thumbnail Tutorial',
              ),
              validator: (v) {
                final t = v?.trim() ?? '';
                if (t.isEmpty) return 'Title is required';
                if (!SkillHerHomeData.isCategoryAllowed(t)) {
                  return 'Cooking / Recipe / Baking content is excluded by SRS.';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),
            const Text(
              'CATEGORY * (7 ALLOWED)',
              style: TextStyle(
                color: SkillHerTheme.navy,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            DropdownButtonFormField<String>(
              initialValue: _selectedCategoryId,
              items: SkillHerHomeData.allowedCategories
                  .map(
                    (cat) => DropdownMenuItem<String>(
                      value: cat.id,
                      child: Text(cat.fullName),
                    ),
                  )
                  .toList(),
              onChanged: (val) {
                if (val != null) setState(() => _selectedCategoryId = val);
              },
            ),
            const SizedBox(height: 4),
            const Text(
              '* Cooking is excluded from selectable categories',
              style: TextStyle(
                color: SkillHerTheme.rose,
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _isService ? 'MIN PRICE (PKR)' : 'DURATION / PAGES',
                        style: const TextStyle(
                          color: SkillHerTheme.navy,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _priceOrDurationController,
                        keyboardType: _isService
                            ? TextInputType.number
                            : TextInputType.text,
                        validator: (v) =>
                            (v == null || v.trim().isEmpty) ? 'Required' : null,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _isService ? 'DELIVERY MODE' : 'RESOURCE TYPE',
                        style: const TextStyle(
                          color: SkillHerTheme.navy,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      if (_isService)
                        DropdownButtonFormField<String>(
                          initialValue: _deliveryMode,
                          items: const <String>['Home / Local', 'Remote']
                              .map(
                                (m) => DropdownMenuItem<String>(
                                  value: m,
                                  child: Text(m),
                                ),
                              )
                              .toList(),
                          onChanged: (val) {
                            if (val != null) setState(() => _deliveryMode = val);
                          },
                        )
                      else
                        DropdownButtonFormField<String>(
                          initialValue: _resourceType,
                          items: const <String>['Video', 'PDF', 'Live Note']
                              .map(
                                (m) => DropdownMenuItem<String>(
                                  value: m,
                                  child: Text(m),
                                ),
                              )
                              .toList(),
                          onChanged: (val) {
                            if (val != null) setState(() => _resourceType = val);
                          },
                        ),
                    ],
                  ),
                ),
              ],
            ),
            if (!_isService) ...[
              const SizedBox(height: 14),
              const Text(
                'LEVEL',
                style: TextStyle(
                  color: SkillHerTheme.navy,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              DropdownButtonFormField<String>(
                initialValue: _level,
                items: const <String>['Beginner', 'Intermediate', 'Advanced']
                    .map(
                      (lvl) => DropdownMenuItem<String>(
                        value: lvl,
                        child: Text(lvl),
                      ),
                    )
                    .toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _level = val);
                },
              ),
            ],
            const SizedBox(height: 14),
            const Text(
              'DESCRIPTION',
              style: TextStyle(
                color: SkillHerTheme.navy,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            TextFormField(
              controller: _descriptionController,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: 'Describe skill, inclusions, turnaround...',
              ),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Please add a short description'
                  : null,
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: _submit,
              style: FilledButton.styleFrom(
                backgroundColor: SkillHerTheme.rose,
                minimumSize: const Size(double.infinity, 52),
              ),
              child: const Text('Submit for Review'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ModeTab extends StatelessWidget {
  const _ModeTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected ? SkillHerTheme.rose : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: selected ? Colors.white : const Color(0xFF5B2D90),
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

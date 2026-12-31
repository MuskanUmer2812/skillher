import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/provider_models.dart';
import '../services/provider_controller.dart';
import '../services/provider_repository.dart';
import '../widgets/provider_common_widgets.dart';
import '../widgets/provider_theme.dart';

/// Add New Service & Edit Service form screen saving to Firestore `"services"`
/// with `providerId` and Firebase Storage image metadata.
class ProviderServiceFormScreen extends StatefulWidget {
  const ProviderServiceFormScreen({
    super.key,
    required this.controller,
    this.existingService,
  });

  final ServiceProviderController controller;
  final ProviderServiceModel? existingService;

  @override
  State<ProviderServiceFormScreen> createState() =>
      _ProviderServiceFormScreenState();
}

class _ProviderServiceFormScreenState extends State<ProviderServiceFormScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _priceCtrl;
  late final TextEditingController _deliveryCtrl;

  late String _category;
  late bool _isActive;
  late ProviderImageRef _image;

  bool get _isEditing => widget.existingService != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingService;
    _titleCtrl = TextEditingController(text: existing?.title ?? '');
    _descCtrl = TextEditingController(text: existing?.description ?? '');
    _priceCtrl = TextEditingController(
      text: existing != null ? '${existing.pricePkr}' : '',
    );
    _deliveryCtrl =
        TextEditingController(text: existing?.deliveryTime ?? '3 Days');
    _category = existing?.category ?? ProviderSkillCategories.all.first;
    _isActive = existing?.isActive ?? true;
    _image = existing?.image ??
        ProviderImageRef(
          storagePath: FirebaseProviderSchema.serviceImageStoragePath(
            widget.controller.providerId,
            'new_service',
          ),
          label: 'Service Cover Image',
          colorValue: 0xFF3730A3,
          iconCodePoint: 0xe15c,
        );
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _priceCtrl.dispose();
    _deliveryCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickServiceImage() async {
    final picked = await showProviderImagePickerDialog(
      context: context,
      title: 'Select Service Image',
      storagePath: _image.storagePath,
      current: _image,
    );
    if (!mounted || picked == null) return;
    setState(() => _image = picked);
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final price = int.tryParse(_priceCtrl.text.trim()) ?? 0;

    final result = await widget.controller.saveServiceListing(
      existingServiceId: widget.existingService?.serviceId,
      title: _titleCtrl.text,
      category: _category,
      description: _descCtrl.text,
      pricePkr: price,
      deliveryTime: _deliveryCtrl.text,
      image: _image,
      isActive: _isActive,
    );
    if (!mounted) return;
    showProviderSnackBar(
      context,
      message: result.message,
      isError: !result.ok,
    );
    if (result.ok) {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    const deliveryPresets = <String>['1 Day', '3 Days', '5 Days', '1 Week'];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isEditing ? 'Edit Service' : 'Add New Service',
          style: const TextStyle(
            color: ProviderTheme.ink,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(gradient: ProviderTheme.screenGradient),
        child: ProviderResponsiveBody(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: ProviderTheme.cardDecoration(radius: 20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ProviderImageThumbnail(image: _image, height: 130),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      onPressed: _pickServiceImage,
                      icon: const Icon(Icons.add_a_photo_outlined, size: 18),
                      label: const Text('Select / Change Service Image'),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _titleCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Service Title *',
                        hintText: 'e.g. Bridal Dress Stitching',
                        prefixIcon: Icon(Icons.design_services_outlined),
                      ),
                      validator: (v) {
                        if (v == null || v.trim().length < 3) {
                          return 'Enter a service title (min 3 chars)';
                        }
                        if (!ProviderSkillCategories.isAllowedText(v)) {
                          return 'Cooking / recipe services are excluded.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: _category,
                      decoration: const InputDecoration(
                        labelText: 'Category *',
                        prefixIcon: Icon(Icons.category_outlined),
                      ),
                      items: ProviderSkillCategories.all
                          .map(
                            (c) => DropdownMenuItem<String>(
                              value: c,
                              child: Text(c),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) setState(() => _category = value);
                      },
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _priceCtrl,
                            keyboardType: TextInputType.number,
                            inputFormatters: <TextInputFormatter>[
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            decoration: const InputDecoration(
                              labelText: 'Price (PKR) *',
                              hintText: 'e.g. 2500',
                              prefixIcon: Icon(Icons.payments_outlined),
                            ),
                            validator: (v) {
                              final parsed = int.tryParse(v?.trim() ?? '');
                              if (parsed == null || parsed <= 0) {
                                return 'Enter valid price';
                              }
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextFormField(
                            controller: _deliveryCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Delivery Time *',
                              hintText: 'e.g. 3 Days',
                              prefixIcon: Icon(Icons.schedule_outlined),
                            ),
                            validator: (v) =>
                                (v == null || v.trim().isEmpty)
                                    ? 'Enter delivery time'
                                    : null,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: deliveryPresets
                          .map(
                            (preset) => ActionChip(
                              label: Text(preset),
                              onPressed: () =>
                                  setState(() => _deliveryCtrl.text = preset),
                            ),
                          )
                          .toList(),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _descCtrl,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Description *',
                        hintText: 'Describe what is included in this service...',
                        prefixIcon: Icon(Icons.description_outlined),
                      ),
                      validator: (v) {
                        if (v == null || v.trim().length < 10) {
                          return 'Description must be at least 10 characters';
                        }
                        if (!ProviderSkillCategories.isAllowedText(v)) {
                          return 'Cooking / recipe descriptions are excluded.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    Material(
                      color: Colors.transparent,
                      child: SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text(
                          'Service Status (Active / Paused)',
                          style: TextStyle(
                            color: ProviderTheme.ink,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        subtitle: Text(
                          _isActive
                              ? 'Active — visible to customers'
                              : 'Paused — hidden from customer discovery',
                          style: const TextStyle(fontSize: 12),
                        ),
                        value: _isActive,
                        activeThumbColor: ProviderTheme.emerald,
                        onChanged: (v) => setState(() => _isActive = v),
                      ),
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: widget.controller.isBusy ? null : _submit,
                      style: FilledButton.styleFrom(
                        backgroundColor: ProviderTheme.berry,
                        minimumSize: const Size(double.infinity, 50),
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
                          : Icon(_isEditing ? Icons.save_outlined : Icons.publish),
                      label: Text(_isEditing ? 'Update Service' : 'Publish Service'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

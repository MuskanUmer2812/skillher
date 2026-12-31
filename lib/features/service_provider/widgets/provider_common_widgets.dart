import 'package:flutter/material.dart';

import '../models/provider_models.dart';
import 'provider_theme.dart';

/// Responsive centered container ensuring crisp mobile and desktop presentation.
class ProviderResponsiveBody extends StatelessWidget {
  const ProviderResponsiveBody({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: ProviderTheme.maxContentWidth(constraints.maxWidth),
          ),
          child: child,
        ),
      ),
    );
  }
}

/// Colored status pill used consistently across Services, Requests, and Chat.
class ProviderStatusBadge extends StatelessWidget {
  const ProviderStatusBadge({
    super.key,
    required this.label,
    required this.backgroundColor,
    required this.textColor,
  });

  factory ProviderStatusBadge.forOrder(OrderLifecycleStatus status) {
    final palette = ProviderTheme.statusColors(status);
    return ProviderStatusBadge(
      label: status.label,
      backgroundColor: palette.bg,
      textColor: palette.fg,
    );
  }

  factory ProviderStatusBadge.forService(bool isActive) {
    return ProviderStatusBadge(
      label: isActive ? 'Active' : 'Paused',
      backgroundColor:
          isActive ? ProviderTheme.primaryTint : const Color(0xFFF1F5F9),
      textColor: isActive ? ProviderTheme.primary : ProviderTheme.muted,
    );
  }

  final String label;
  final Color backgroundColor;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: textColor,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

/// Friendly empty state card shown whenever a list or filter returns zero rows.
class ProviderEmptyState extends StatelessWidget {
  const ProviderEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
      decoration: ProviderTheme.cardDecoration(radius: 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: ProviderTheme.roseTint,
            child: Icon(icon, color: ProviderTheme.berry, size: 28),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: ProviderTheme.ink,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: ProviderTheme.muted,
              fontSize: 13,
              height: 1.4,
            ),
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: onAction,
              style: FilledButton.styleFrom(
                backgroundColor: ProviderTheme.berry,
                minimumSize: const Size(0, 42),
              ),
              icon: const Icon(Icons.add, size: 18),
              label: Text(actionLabel!),
            ),
          ],
        ],
      ),
    );
  }
}

/// Renders either an uploaded network image (when live Firebase URL exists)
/// or a styled sample artwork tile with Firebase Storage readiness badge.
class ProviderImageThumbnail extends StatelessWidget {
  const ProviderImageThumbnail({
    super.key,
    required this.image,
    this.height = 96,
    this.width = double.infinity,
    this.borderRadius = 14,
  });

  final ProviderImageRef image;
  final double height;
  final double width;
  final double borderRadius;

  IconData _resolvedIcon() {
    switch (image.colorValue) {
      case 0xFF7C3AED:
        return Icons.auto_awesome_outlined;
      case 0xFF0D9488:
        return Icons.palette_outlined;
      case 0xFF2563EB:
        return Icons.code_rounded;
      case 0xFFD97706:
        return Icons.work_outline_rounded;
      default:
        return Icons.checkroom_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasUrl = image.imageUrl != null && image.imageUrl!.trim().isNotEmpty;

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Container(
        height: height,
        width: width,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[
              image.color.withValues(alpha: 0.16),
              image.color.withValues(alpha: 0.34),
            ],
          ),
        ),
        child: hasUrl
            ? Image.network(
                image.imageUrl!,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _SampleArtwork(
                  label: image.label,
                  accent: image.color,
                  icon: _resolvedIcon(),
                ),
              )
            : _SampleArtwork(
                label: image.label,
                accent: image.color,
                icon: _resolvedIcon(),
              ),
      ),
    );
  }
}

class _SampleArtwork extends StatelessWidget {
  const _SampleArtwork({
    required this.label,
    required this.accent,
    required this.icon,
  });

  final String label;
  final Color accent;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: accent,
              child: Icon(icon, color: Colors.white, size: 20),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: ProviderTheme.ink,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Interactive image selector dialog supporting sample presets + optional URL,
/// structured so Firebase Storage upload plugs right in.
Future<ProviderImageRef?> showProviderImagePickerDialog({
  required BuildContext context,
  required String title,
  required String storagePath,
  ProviderImageRef? current,
}) {
  return showDialog<ProviderImageRef>(
    context: context,
    builder: (_) => _ProviderImagePickerDialog(
      title: title,
      storagePath: storagePath,
      current: current,
    ),
  );
}

class _ProviderImagePickerDialog extends StatefulWidget {
  const _ProviderImagePickerDialog({
    required this.title,
    required this.storagePath,
    this.current,
  });

  final String title;
  final String storagePath;
  final ProviderImageRef? current;

  @override
  State<_ProviderImagePickerDialog> createState() =>
      _ProviderImagePickerDialogState();
}

class _ProviderImagePickerDialogState
    extends State<_ProviderImagePickerDialog> {
  static const _presets = <({String label, int color, int icon})>[
    (label: 'Stitching & Tailoring', color: 0xFF3730A3, icon: 0xe15c),
    (label: 'Makeup & Beauty', color: 0xFF3730A3, icon: 0xe0aa),
    (label: 'Graphic Design', color: 0xFF3730A3, icon: 0xe467),
    (label: 'Web Development', color: 0xFF3730A3, icon: 0xe86f),
    (label: 'Freelancing Showcase', color: 0xFF3730A3, icon: 0xe943),
  ];

  late final TextEditingController _urlCtrl;
  late final TextEditingController _labelCtrl;
  late ProviderImageRef _selected;

  @override
  void initState() {
    super.initState();
    _urlCtrl = TextEditingController(text: widget.current?.imageUrl ?? '');
    _labelCtrl = TextEditingController(
      text: widget.current?.label ?? _presets.first.label,
    );
    _selected = widget.current ??
        ProviderImageRef(
          storagePath: widget.storagePath,
          label: _presets.first.label,
          colorValue: _presets.first.color,
          iconCodePoint: _presets.first.icon,
        );
  }

  @override
  void dispose() {
    _urlCtrl.dispose();
    _labelCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.title,
        style: const TextStyle(
          color: ProviderTheme.ink,
          fontSize: 17,
          fontWeight: FontWeight.w800,
        ),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Choose sample preview or enter Firebase Storage / image URL:',
              style: TextStyle(color: ProviderTheme.muted, fontSize: 12),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _presets.map((preset) {
                final active = _selected.colorValue == preset.color &&
                    _labelCtrl.text == preset.label;
                return ChoiceChip(
                  label: Text(preset.label),
                  selected: active,
                  selectedColor: Color(preset.color),
                  labelStyle: TextStyle(
                    color: active ? Colors.white : ProviderTheme.ink,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                  ),
                  onSelected: (_) {
                    setState(() {
                      _labelCtrl.text = preset.label;
                      _selected = ProviderImageRef(
                        storagePath: widget.storagePath,
                        label: preset.label,
                        colorValue: preset.color,
                        iconCodePoint: preset.icon,
                        imageUrl: _urlCtrl.text.trim().isEmpty
                            ? null
                            : _urlCtrl.text.trim(),
                      );
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _labelCtrl,
              decoration: const InputDecoration(
                labelText: 'Image Label *',
                hintText: 'e.g. Custom Bridal Work',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _urlCtrl,
              decoration: const InputDecoration(
                labelText: 'Image URL (optional)',
                hintText: 'https://...',
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            final cleanLabel = _labelCtrl.text.trim().isEmpty
                ? 'Sample Work'
                : _labelCtrl.text.trim();
            final url = _urlCtrl.text.trim();
            Navigator.of(context).pop(
              ProviderImageRef(
                storagePath: widget.storagePath,
                label: cleanLabel,
                colorValue: _selected.colorValue,
                iconCodePoint: _selected.iconCodePoint,
                imageUrl: url.isEmpty ? null : url,
              ),
            );
          },
          style: FilledButton.styleFrom(backgroundColor: ProviderTheme.berry),
          child: const Text('Use Image'),
        ),
      ],
    );
  }
}

/// Visual 5-stage progress tracker:
/// Pending -> Accepted -> In Progress -> Delivered -> Completed.
class OrderProgressStepper extends StatelessWidget {
  const OrderProgressStepper({
    super.key,
    required this.status,
  });

  final OrderLifecycleStatus status;

  static const List<OrderLifecycleStatus> _stages = <OrderLifecycleStatus>[
    OrderLifecycleStatus.pending,
    OrderLifecycleStatus.accepted,
    OrderLifecycleStatus.inProgress,
    OrderLifecycleStatus.delivered,
    OrderLifecycleStatus.completed,
  ];

  @override
  Widget build(BuildContext context) {
    if (status == OrderLifecycleStatus.declined) {
      return Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: const Color(0xFFFEE2E2),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Row(
          children: [
            Icon(Icons.cancel_outlined, color: ProviderTheme.crimson, size: 18),
            SizedBox(width: 8),
            Text(
              'Request Declined',
              style: TextStyle(
                color: ProviderTheme.crimson,
                fontWeight: FontWeight.w700,
                fontSize: 12.5,
              ),
            ),
          ],
        ),
      );
    }

    final activeIdx = status.stepIndex;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: ProviderTheme.bgMid,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: ProviderTheme.border),
      ),
      child: Row(
        children: List<Widget>.generate(_stages.length, (index) {
          final stage = _stages[index];
          final reached = index <= activeIdx;
          return Expanded(
            child: Column(
              children: [
                Row(
                  children: [
                    if (index > 0)
                      Expanded(
                        child: Container(
                          height: 2.5,
                          color: reached
                              ? ProviderTheme.berry
                              : ProviderTheme.border,
                        ),
                      )
                    else
                      const Spacer(),
                    CircleAvatar(
                      radius: 10,
                      backgroundColor:
                          reached ? ProviderTheme.berry : ProviderTheme.border,
                      child: Icon(
                        reached ? Icons.check : Icons.circle,
                        size: 11,
                        color: reached ? Colors.white : ProviderTheme.muted,
                      ),
                    ),
                    if (index < _stages.length - 1)
                      Expanded(
                        child: Container(
                          height: 2.5,
                          color: index < activeIdx
                              ? ProviderTheme.berry
                              : ProviderTheme.border,
                        ),
                      )
                    else
                      const Spacer(),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  stage.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 9.5,
                    fontWeight: reached ? FontWeight.w700 : FontWeight.w500,
                    color: reached ? ProviderTheme.ink : ProviderTheme.muted,
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}

/// Global helper to show consistent success / error feedback SnackBars.
void showProviderSnackBar(
  BuildContext context, {
  required String message,
  bool isError = false,
}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 2),
        backgroundColor: isError ? ProviderTheme.crimson : ProviderTheme.berryDark,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
}

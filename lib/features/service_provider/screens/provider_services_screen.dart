import 'package:flutter/material.dart';

import '../models/provider_models.dart';
import '../services/provider_controller.dart';
import '../widgets/provider_common_widgets.dart';
import '../widgets/provider_theme.dart';
import 'provider_service_form_screen.dart';

/// 3. Publish and Edit Services (My Services) screen.
/// Shows provider's published services (`services` collection with `providerId`),
/// supports Add New Service, Edit, Pause/Activate, and Delete.
class ProviderServicesScreen extends StatelessWidget {
  const ProviderServicesScreen({
    super.key,
    required this.controller,
  });

  final ServiceProviderController controller;

  Future<void> _openForm(
    BuildContext context, {
    ProviderServiceModel? existing,
  }) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ProviderServiceFormScreen(
          controller: controller,
          existingService: existing,
        ),
      ),
    );
  }

  Future<void> _togglePause(
    BuildContext context,
    ProviderServiceModel service,
  ) async {
    final res = await controller.toggleServiceActive(service);
    if (!context.mounted) return;
    showProviderSnackBar(context, message: res.message, isError: !res.ok);
  }

  Future<void> _confirmDelete(
    BuildContext context,
    ProviderServiceModel service,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Service?'),
        content: Text(
          'Remove "${service.title}" permanently from your services list?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(backgroundColor: ProviderTheme.crimson),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final res = await controller.removeService(service);
    if (!context.mounted) return;
    showProviderSnackBar(context, message: res.message, isError: !res.ok);
  }

  @override
  Widget build(BuildContext context) {
    final services = controller.services;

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
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'My Services',
                          style: TextStyle(
                            color: ProviderTheme.ink,
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          '${controller.activeServicesCount} Active • ${services.length} Total',
                          style: const TextStyle(
                            color: ProviderTheme.muted,
                            fontSize: 12.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  FilledButton.icon(
                    onPressed: () => _openForm(context),
                    style: FilledButton.styleFrom(
                      backgroundColor: ProviderTheme.berry,
                      minimumSize: const Size(0, 42),
                    ),
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Add New Service'),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              if (services.isEmpty)
                ProviderEmptyState(
                  icon: Icons.design_services_outlined,
                  title: 'No services published yet',
                  subtitle:
                      'Publish your first women-led skill service so customers can discover and hire you.',
                  actionLabel: 'Add New Service',
                  onAction: () => _openForm(context),
                )
              else
                ...services.map(
                  (svc) => Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: ProviderTheme.cardDecoration(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(
                                width: 92,
                                child: ProviderImageThumbnail(
                                  image: svc.image,
                                  height: 92,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            svc.title,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              color: ProviderTheme.ink,
                                              fontSize: 15,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        ProviderStatusBadge.forService(
                                          svc.isActive,
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${svc.category} • ${svc.deliveryTime}',
                                      style: const TextStyle(
                                        color: ProviderTheme.orchid,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      svc.description,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: ProviderTheme.muted,
                                        fontSize: 12,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      'PKR ${svc.pricePkr}',
                                      style: const TextStyle(
                                        color: ProviderTheme.berry,
                                        fontSize: 15,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const Divider(height: 20),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              OutlinedButton.icon(
                                onPressed: () =>
                                    _openForm(context, existing: svc),
                                style: OutlinedButton.styleFrom(
                                  minimumSize: const Size(0, 36),
                                ),
                                icon: const Icon(Icons.edit_outlined, size: 16),
                                label: const Text('Edit'),
                              ),
                              OutlinedButton.icon(
                                onPressed: controller.isBusy
                                    ? null
                                    : () => _togglePause(context, svc),
                                style: OutlinedButton.styleFrom(
                                  minimumSize: const Size(0, 36),
                                ),
                                icon: Icon(
                                  svc.isActive
                                      ? Icons.pause_circle_outline
                                      : Icons.play_circle_outline,
                                  size: 16,
                                ),
                                label: Text(svc.isActive ? 'Pause' : 'Activate'),
                              ),
                              TextButton.icon(
                                onPressed: controller.isBusy
                                    ? null
                                    : () => _confirmDelete(context, svc),
                                style: TextButton.styleFrom(
                                  foregroundColor: ProviderTheme.crimson,
                                  minimumSize: const Size(0, 36),
                                ),
                                icon: const Icon(Icons.delete_outline, size: 16),
                                label: const Text('Delete'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

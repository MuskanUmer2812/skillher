import 'package:flutter/material.dart';

import '../services/admin_controller.dart';
import '../widgets/admin_theme.dart';

/// 3. Manage Categories screen.
/// Shows strictly the 7 approved categories (Stitching, Makeup, Mehndi,
/// Graphic Design, Tutoring, Web Dev, Freelancing) with Enable/Disable switches
/// and strict Cooking/Baking exclusion enforcement.
class AdminCategoriesScreen extends StatefulWidget {
  const AdminCategoriesScreen({
    super.key,
    required this.controller,
    required this.onBackToUsers,
    required this.onNextToModerate,
    this.onBackToLogin,
  });

  final AdminController controller;
  final VoidCallback onBackToUsers;
  final VoidCallback onNextToModerate;
  final VoidCallback? onBackToLogin;

  @override
  State<AdminCategoriesScreen> createState() => _AdminCategoriesScreenState();
}

class _AdminCategoriesScreenState extends State<AdminCategoriesScreen> {
  final TextEditingController _addCategoryCtrl = TextEditingController();

  @override
  void dispose() {
    _addCategoryCtrl.dispose();
    super.dispose();
  }

  void _attemptAdd() {
    final res = widget.controller.attemptAddCategory(_addCategoryCtrl.text);
    showAdminSnackBar(context, message: res.message, isError: !res.ok);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        if (!widget.controller.isAdminAuthorized) {
          return AdminAccessBlockedView(onBackToLogin: widget.onBackToLogin);
        }

        final ctrl = widget.controller;
        final categories = ctrl.categories;
        final blockedMsg = ctrl.lastCategoryBlockedMessage;

        return AdminResponsiveBody(
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
                  children: [
                    // ── Header + Policy Guard Card ───────────────────────
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: AdminTheme.cardDecoration(radius: 18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Manage Categories',
                            style: TextStyle(
                              color: AdminTheme.ink,
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Only these 7 approved categories are permitted. Cooking and Baking are excluded and cannot be added.',
                            style: TextStyle(
                              color: AdminTheme.muted,
                              fontSize: 12.5,
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _addCategoryCtrl,
                                  decoration: InputDecoration(
                                    hintText:
                                        'Try adding a category name...',
                                    hintStyle: const TextStyle(
                                      color: AdminTheme.muted,
                                      fontSize: 13,
                                    ),
                                    filled: true,
                                    fillColor: AdminTheme.bg,
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 10,
                                    ),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: const BorderSide(
                                        color: AdminTheme.border,
                                      ),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: const BorderSide(
                                        color: AdminTheme.border,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              FilledButton(
                                onPressed: _attemptAdd,
                                style: FilledButton.styleFrom(
                                  backgroundColor: AdminTheme.primary,
                                  minimumSize: const Size(0, 44),
                                ),
                                child: const Text('Add'),
                              ),
                            ],
                          ),
                          if (blockedMsg != null) ...[
                            const SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AdminTheme.crimsonTint,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color:
                                      AdminTheme.crimson.withValues(alpha: 0.35),
                                ),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.block_rounded,
                                    color: AdminTheme.crimson,
                                    size: 18,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      blockedMsg,
                                      style: const TextStyle(
                                        color: AdminTheme.crimson,
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),

                    const SizedBox(height: 14),

                    // ── 7 Approved Categories Toggle List ────────────────
                    ...categories.map((cat) {
                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        decoration: AdminTheme.cardDecoration(radius: 16),
                        child: Material(
                          color: Colors.transparent,
                          borderRadius: BorderRadius.circular(16),
                          clipBehavior: Clip.antiAlias,
                          child: SwitchListTile(
                            value: cat.isEnabled,
                            activeThumbColor: AdminTheme.primary,
                            title: Text(
                              cat.name,
                              style: const TextStyle(
                                color: AdminTheme.ink,
                                fontSize: 14.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            subtitle: Text(
                              cat.isEnabled
                                  ? 'Enabled for customer discovery'
                                  : 'Disabled by administrator',
                              style: const TextStyle(
                                color: AdminTheme.muted,
                                fontSize: 12,
                              ),
                            ),
                            secondary: AdminStatusPill(
                              label: cat.isEnabled ? 'Enabled' : 'Disabled',
                              isNeutral: !cat.isEnabled,
                            ),
                            onChanged: (enabled) {
                              ctrl.toggleCategoryEnabled(cat.id, enabled);
                              showAdminSnackBar(
                                context,
                                message:
                                    '${cat.name} ${enabled ? 'enabled' : 'disabled'}.',
                              );
                            },
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ),

              // ── Sequential Flow Footer ─────────────────────────────────
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(top: BorderSide(color: AdminTheme.border)),
                ),
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    TextButton.icon(
                      onPressed: widget.onBackToUsers,
                      style: TextButton.styleFrom(
                        minimumSize: const Size(0, 40),
                      ),
                      icon: const Icon(Icons.arrow_back_rounded, size: 17),
                      label: const Text('Users & Roles'),
                    ),
                    FilledButton.icon(
                      onPressed: widget.onNextToModerate,
                      style: FilledButton.styleFrom(
                        backgroundColor: AdminTheme.primary,
                        minimumSize: const Size(0, 42),
                      ),
                      icon: const Icon(Icons.arrow_forward_rounded, size: 17),
                      label: const Text('Next: Moderate Content'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

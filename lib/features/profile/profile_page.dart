import 'package:flutter/material.dart';

import '../../core/theme/skillher_theme.dart';
import '../../widgets/skillher_scope.dart';
import '../admin/admin_console_page.dart';
import '../create/create_listing_page.dart';
import '../home/models/home_models.dart';
import '../requests/service_requests_page.dart';
import '../services/service_detail_page.dart';

/// WF-09 User Profile & Portfolio aligned with SkillHer SRS Page 13.
class ProfilePage extends StatefulWidget {
  const ProfilePage({
    super.key,
    required this.onSwitchRoleTap,
    required this.onSignOutTap,
  });

  final VoidCallback onSwitchRoleTap;
  final VoidCallback onSignOutTap;

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  int _sectionTab = 1; // 0: About, 1: Portfolio, 2: Services

  Future<void> _showEditProfileDialog() async {
    final user = SkillHerScope.of(context).currentUser;
    final result = await showDialog<({String name, String city, String bio})>(
      context: context,
      builder: (_) => _EditProfileDialog(
        initialName: user.fullName,
        initialCity: user.city,
        initialBio: user.bio,
      ),
    );
    if (!mounted || result == null) return;
    SkillHerScope.of(context).updateProfile(
      fullName: result.name,
      city: result.city,
      bio: result.bio,
    );
  }

  Future<void> _showAddWorkDialog() async {
    final result =
        await showDialog<({String title, String categoryId, String desc})>(
      context: context,
      builder: (_) => const _AddWorkDialog(),
    );
    if (!mounted || result == null || result.title.trim().isEmpty) return;
    final err = SkillHerScope.of(context).addPortfolioItem(
      title: result.title,
      description: result.desc,
      categoryId: result.categoryId,
      mediaType: 'image',
    );
    if (err != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(err)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = SkillHerScope.of(context);
    final user = state.currentUser;
    final portfolio = state.portfolioForUser(user.userId);
    final myServices = state.servicesForProvider(user.userId);
    final ordersCount = user.isWomanProvider
        ? state.receivedRequests.length
        : state.sentRequests.length;

    return LayoutBuilder(
      builder: (context, constraints) => Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: SkillHerTheme.maxContentWidth(constraints.maxWidth),
          ),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Expanded(
                  child: Text(
                    'My Profile',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: SkillHerTheme.navy,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Switch Active Role',
                  onPressed: widget.onSwitchRoleTap,
                  icon: const Icon(
                    Icons.settings_outlined,
                    color: SkillHerTheme.indigo,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(3),
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: <Color>[
                        SkillHerTheme.indigo,
                        SkillHerTheme.teal,
                        SkillHerTheme.rose,
                      ],
                    ),
                  ),
                  child: CircleAvatar(
                    radius: 32,
                    backgroundColor: SkillHerTheme.indigoTint,
                    child: Text(
                      user.initials,
                      style: const TextStyle(
                        color: SkillHerTheme.navy,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.fullName,
                        style: const TextStyle(
                          color: SkillHerTheme.navy,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        '${user.city} • ${user.gender.label}',
                        style: const TextStyle(
                          color: SkillHerTheme.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        children: user.roles
                            .map(
                              (r) => Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: r == SkillHerRole.provider
                                      ? SkillHerTheme.roseTint
                                      : SkillHerTheme.infoSurface,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  r.label,
                                  style: TextStyle(
                                    color: r == SkillHerRole.provider
                                        ? SkillHerTheme.rose
                                        : const Color(0xFF0F766E),
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
              decoration: SkillHerTheme.proCardDecoration(radius: 18),
              child: Row(
                children: [
                  Expanded(
                    child: _ProfileStat('${myServices.length}', 'Services'),
                  ),
                  Expanded(
                    child: _ProfileStat('${portfolio.length}', 'Portfolio'),
                  ),
                  Expanded(
                    child: _ProfileStat('$ordersCount', 'Orders'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _showEditProfileDialog,
                    child: const Text('Edit Profile'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const ServiceRequestsPage(),
                        ),
                      );
                    },
                    child: const Text('My Requests'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                _SectionTab(
                  label: 'About',
                  selected: _sectionTab == 0,
                  onTap: () => setState(() => _sectionTab = 0),
                ),
                _SectionTab(
                  label: 'Portfolio',
                  selected: _sectionTab == 1,
                  onTap: () => setState(() => _sectionTab = 1),
                ),
                _SectionTab(
                  label: 'Services',
                  selected: _sectionTab == 2,
                  onTap: () => setState(() => _sectionTab = 2),
                ),
              ],
            ),
            const Divider(height: 20),
            if (_sectionTab == 0)
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: SkillHerTheme.border),
                  boxShadow: SkillHerTheme.elevatedShadow,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user.bio,
                      style: const TextStyle(color: SkillHerTheme.navy),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Email: ${user.email}',
                      style: const TextStyle(
                        color: SkillHerTheme.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              )
            else if (_sectionTab == 1)
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 1.25,
                children: [
                  ...portfolio.map(
                    (item) => Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: SkillHerTheme.border),
                        boxShadow: SkillHerTheme.elevatedShadow,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.photo_library_outlined,
                            color: SkillHerTheme.indigo,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            item.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: SkillHerTheme.navy,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            item.tagLabel,
                            style: const TextStyle(
                              color: SkillHerTheme.textSecondary,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  InkWell(
                    onTap: _showAddWorkDialog,
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      decoration: BoxDecoration(
                        color: SkillHerTheme.infoSurface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: SkillHerTheme.teal,
                          width: 1.4,
                        ),
                      ),
                      child: const Center(
                        child: Text(
                          '+ Add Work',
                          style: TextStyle(
                            color: Color(0xFF0F766E),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              )
            else
              Column(
                children: [
                  ...myServices.map(
                    (svc) => Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        title: Text(svc.title),
                        subtitle: Text('PKR ${svc.priceMinPkr}+ • ${svc.status.label}'),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => ServiceDetailPage(service: svc),
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (user.isWomanProvider)
                    OutlinedButton.icon(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                const CreateListingPage(initialIsService: true),
                          ),
                        );
                      },
                      icon: const Icon(Icons.add),
                      label: const Text('Create New Service (WF-13)'),
                    ),
                ],
              ),
            const SizedBox(height: 18),
            if (user.isAdmin || state.activeRole == SkillHerRole.admin) ...[
              FilledButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => AdminConsolePage(
                        onOpenMarketplace: () => Navigator.of(context).pop(),
                        onSignOut: widget.onSignOutTap,
                      ),
                    ),
                  );
                },
                style: FilledButton.styleFrom(
                  backgroundColor: SkillHerTheme.navy,
                ),
                icon: const Icon(Icons.admin_panel_settings_outlined),
                label: const Text('Open Admin Console (WF-14)'),
              ),
              const SizedBox(height: 10),
            ],
            OutlinedButton.icon(
              onPressed: widget.onSignOutTap,
              icon: const Icon(Icons.logout_rounded),
              label: const Text('Sign Out'),
            ),
          ],
        ),
          ),
        ),
    );
  }
}

class _ProfileStat extends StatelessWidget {
  const _ProfileStat(this.value, this.label);

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            color: SkillHerTheme.navy,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            color: SkillHerTheme.textSecondary,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}

class _SectionTab extends StatelessWidget {
  const _SectionTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Column(
          children: [
            Text(
              label,
              style: TextStyle(
                color: selected
                    ? SkillHerTheme.indigo
                    : SkillHerTheme.textSecondary,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Container(
              height: 3,
              color: selected ? SkillHerTheme.indigo : Colors.transparent,
            ),
          ],
        ),
      ),
    );
  }
}

class _EditProfileDialog extends StatefulWidget {
  const _EditProfileDialog({
    required this.initialName,
    required this.initialCity,
    required this.initialBio,
  });

  final String initialName;
  final String initialCity;
  final String initialBio;

  @override
  State<_EditProfileDialog> createState() => _EditProfileDialogState();
}

class _EditProfileDialogState extends State<_EditProfileDialog> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _cityCtrl;
  late final TextEditingController _bioCtrl;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.initialName);
    _cityCtrl = TextEditingController(text: widget.initialCity);
    _bioCtrl = TextEditingController(text: widget.initialBio);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _cityCtrl.dispose();
    _bioCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit Profile'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nameCtrl,
              decoration: const InputDecoration(labelText: 'Full Name'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _cityCtrl,
              decoration: const InputDecoration(labelText: 'City'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _bioCtrl,
              maxLines: 2,
              decoration: const InputDecoration(labelText: 'Bio'),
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
          onPressed: () => Navigator.of(context).pop((
            name: _nameCtrl.text,
            city: _cityCtrl.text,
            bio: _bioCtrl.text,
          )),
          style: FilledButton.styleFrom(minimumSize: const Size(0, 40)),
          child: const Text('Save'),
        ),
      ],
    );
  }
}

class _AddWorkDialog extends StatefulWidget {
  const _AddWorkDialog();

  @override
  State<_AddWorkDialog> createState() => _AddWorkDialogState();
}

class _AddWorkDialogState extends State<_AddWorkDialog> {
  final TextEditingController _titleCtrl = TextEditingController();
  final TextEditingController _descCtrl = TextEditingController();
  String _categoryId = SkillHerHomeData.allowedCategories.first.id;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Portfolio Work'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _titleCtrl,
            decoration: const InputDecoration(labelText: 'Work Title'),
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            initialValue: _categoryId,
            items: SkillHerHomeData.allowedCategories
                .map(
                  (c) => DropdownMenuItem<String>(
                    value: c.id,
                    child: Text(c.label),
                  ),
                )
                .toList(),
            onChanged: (v) {
              if (v != null) setState(() => _categoryId = v);
            },
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _descCtrl,
            decoration: const InputDecoration(labelText: 'Tools / Details'),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop((
            title: _titleCtrl.text,
            categoryId: _categoryId,
            desc: _descCtrl.text,
          )),
          style: FilledButton.styleFrom(minimumSize: const Size(0, 40)),
          child: const Text('Add'),
        ),
      ],
    );
  }
}

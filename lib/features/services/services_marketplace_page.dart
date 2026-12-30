import 'package:flutter/material.dart';

import '../../core/theme/skillher_theme.dart';
import '../../widgets/skillher_scope.dart';
import '../create/create_listing_page.dart';
import '../home/models/home_models.dart';
import 'service_detail_page.dart';

/// WF-07 Services Marketplace Tab aligned with SkillHer SRS Page 12.
/// Accessible to both Male & Female customers; `+ Post Service` shown for Women Providers.
class ServicesMarketplacePage extends StatefulWidget {
  const ServicesMarketplacePage({super.key});

  @override
  State<ServicesMarketplacePage> createState() =>
      _ServicesMarketplacePageState();
}

class _ServicesMarketplacePageState extends State<ServicesMarketplacePage> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  String? _selectedCatId;
  String _sortBy = 'Top Rated'; // Top Rated | Lowest Price | Most Orders

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _formatPkr(int amount) {
    final s = amount.toString();
    if (s.length <= 3) return s;
    return '${s.substring(0, s.length - 3)},${s.substring(s.length - 3)}';
  }

  @override
  Widget build(BuildContext context) {
    final state = SkillHerScope.of(context);
    final list = state.activeServices.where((s) {
      final matchesCat = _selectedCatId == null || s.categoryId == _selectedCatId;
      final matchesQuery = _query.isEmpty ||
          s.title.toLowerCase().contains(_query.toLowerCase()) ||
          s.providerName.toLowerCase().contains(_query.toLowerCase()) ||
          s.categoryLabel.toLowerCase().contains(_query.toLowerCase());
      return matchesCat && matchesQuery;
    }).toList();

    if (_sortBy == 'Lowest Price') {
      list.sort((a, b) => a.priceMinPkr.compareTo(b.priceMinPkr));
    } else if (_sortBy == 'Most Orders') {
      list.sort((a, b) => b.orderCount.compareTo(a.orderCount));
    } else {
      list.sort((a, b) => b.ratingAvg.compareTo(a.ratingAvg));
    }

    final showPostFab =
        state.currentUser.isWomanProvider || state.activeRole == SkillHerRole.provider;

    return Stack(
      children: [
        LayoutBuilder(
          builder: (context, constraints) => Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: SkillHerTheme.maxContentWidth(constraints.maxWidth),
              ),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 84),
                children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Expanded(
                      child: Text(
                        'Services Marketplace',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: SkillHerTheme.navy,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: SkillHerTheme.infoSurface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFF99F6E4)),
                      ),
                      child: const Text(
                        'Open: M / F',
                        style: TextStyle(
                          color: Color(0xFF0F766E),
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        onChanged: (v) => setState(() => _query = v.trim()),
                        decoration: const InputDecoration(
                          hintText: 'Search services or providers...',
                          prefixIcon: Icon(Icons.search_rounded),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    PopupMenuButton<String>(
                      initialValue: _sortBy,
                      onSelected: (val) => setState(() => _sortBy = val),
                      itemBuilder: (_) => const <PopupMenuEntry<String>>[
                        PopupMenuItem(value: 'Top Rated', child: Text('Top Rated')),
                        PopupMenuItem(
                          value: 'Lowest Price',
                          child: Text('Lowest Price'),
                        ),
                        PopupMenuItem(
                          value: 'Most Orders',
                          child: Text('Most Orders'),
                        ),
                      ],
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: SkillHerTheme.border),
                        ),
                        child: const Text(
                          'Sort ▾',
                          style: TextStyle(
                            color: SkillHerTheme.navy,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 40,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      ChoiceChip(
                        label: const Text('All (7)'),
                        selected: _selectedCatId == null,
                        selectedColor: SkillHerTheme.indigo,
                        labelStyle: TextStyle(
                          color: _selectedCatId == null
                              ? Colors.white
                              : SkillHerTheme.navy,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                        onSelected: (_) => setState(() => _selectedCatId = null),
                      ),
                      const SizedBox(width: 8),
                      ...state.activeCategories.map(
                        (cat) => Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(cat.label),
                            selected: _selectedCatId == cat.id,
                            selectedColor: SkillHerTheme.indigo,
                            labelStyle: TextStyle(
                              color: _selectedCatId == cat.id
                                  ? Colors.white
                                  : SkillHerTheme.navy,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                            onSelected: (_) =>
                                setState(() => _selectedCatId = cat.id),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                ...list.map(
                  (service) {
                    final palette =
                        SkillHerTheme.categoryPalette(service.categoryId);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: InkWell(
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  ServiceDetailPage(service: service),
                            ),
                          );
                        },
                        borderRadius: BorderRadius.circular(18),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: SkillHerTheme.border),
                            boxShadow: SkillHerTheme.elevatedShadow,
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 66,
                                height: 66,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: <Color>[
                                      palette.gradStart,
                                      palette.gradEnd,
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Center(
                                  child: CircleAvatar(
                                    radius: 20,
                                    backgroundColor: palette.circleBg,
                                    child: Icon(
                                      service.icon,
                                      color: palette.iconColor,
                                      size: 22,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      service.categoryLabel,
                                      style: const TextStyle(
                                        color: SkillHerTheme.teal,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    Text(
                                      service.title,
                                      style: const TextStyle(
                                        color: SkillHerTheme.navy,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    Text(
                                      '${service.providerName} • ${service.deliveryMode}',
                                      style: const TextStyle(
                                        color: SkillHerTheme.textSecondary,
                                        fontSize: 12,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      service.ratingAvg > 0
                                          ? 'PKR ${_formatPkr(service.priceMinPkr)}+ • ★ ${service.ratingAvg}'
                                          : 'PKR ${_formatPkr(service.priceMinPkr)}+ • ${service.orderCount} orders',
                                      style: const TextStyle(
                                        color: SkillHerTheme.rose,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
        ),
        if (showPostFab)
          Positioned(
            right: 16,
            bottom: 16,
            child: FloatingActionButton.extended(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) =>
                        const CreateListingPage(initialIsService: true),
                  ),
                );
              },
              backgroundColor: SkillHerTheme.rose,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add),
              label: const Text('Post Service'),
            ),
          ),
      ],
    );
  }
}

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
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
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
                          color: Color(0xFF5B2D90),
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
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
                        color: const Color(0xFFFCE7F3),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Text(
                        'Open: M / F',
                        style: TextStyle(
                          color: Color(0xFFDB2777),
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
                          border: Border.all(color: const Color(0xFFF1D4EA)),
                        ),
                        child: const Text(
                          'Sort ▾',
                          style: TextStyle(
                            color: Color(0xFF5B2D90),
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
                        selectedColor: const Color(0xFF7C3AED),
                        labelStyle: TextStyle(
                          color: _selectedCatId == null
                              ? Colors.white
                              : const Color(0xFF5B2D90),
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
                            selectedColor: const Color(0xFF7C3AED),
                            labelStyle: TextStyle(
                              color: _selectedCatId == cat.id
                                  ? Colors.white
                                  : const Color(0xFF5B2D90),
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
                  (service) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: InkWell(
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => ServiceDetailPage(service: service),
                          ),
                        );
                      },
                      borderRadius: BorderRadius.circular(18),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: const Color(0xFFF1D4EA)),
                          boxShadow: const <BoxShadow>[
                            BoxShadow(
                              color: Color(0x148B5CF6),
                              blurRadius: 14,
                              offset: Offset(0, 5),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 66,
                              height: 66,
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: <Color>[
                                    Color(0xFFFCE7F3),
                                    Color(0xFFF3E8FF),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Icon(
                                service.icon,
                                color: const Color(0xFF7C3AED),
                                size: 30,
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
                                      color: Color(0xFF5B2D90),
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    '${service.providerName} • ${service.deliveryMode}',
                                    style: const TextStyle(
                                      color: Color(0xFF7A688A),
                                      fontSize: 12,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'PKR ${_formatPkr(service.priceMinPkr)}+ • ★ ${service.ratingAvg}',
                                    style: const TextStyle(
                                      color: Color(0xFFDB2777),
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
                  ),
                ),
              ],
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

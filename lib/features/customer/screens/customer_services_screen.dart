import 'package:flutter/material.dart';

import '../../service_provider/widgets/provider_common_widgets.dart';
import '../../service_provider/widgets/provider_theme.dart';
import '../models/customer_models.dart';
import '../services/customer_controller.dart';
import '../widgets/customer_common_widgets.dart';
import 'customer_service_detail_screen.dart';

/// Screen 2: All Services List & Multi-Criteria Filter (Category, Price, City).
/// Accessible in Guest Mode without registration.
class CustomerServicesScreen extends StatefulWidget {
  const CustomerServicesScreen({
    super.key,
    required this.controller,
    required this.onRequireAuth,
  });

  final CustomerController controller;
  final Future<bool> Function(String promptMessage) onRequireAuth;

  @override
  State<CustomerServicesScreen> createState() => _CustomerServicesScreenState();
}

class _CustomerServicesScreenState extends State<CustomerServicesScreen> {
  late final TextEditingController _searchCtrl;

  static const List<String> _priceBands = <String>[
    'All',
    'Under 3,000',
    '3,000 - 6,000',
    '6,000+',
  ];

  @override
  void initState() {
    super.initState();
    _searchCtrl = TextEditingController(text: widget.controller.searchQuery);
  }

  @override
  void didUpdateWidget(covariant CustomerServicesScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_searchCtrl.text != widget.controller.searchQuery) {
      _searchCtrl.text = widget.controller.searchQuery;
    }
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _openDetail(CustomerServiceItem service) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CustomerServiceDetailScreen(
          controller: widget.controller,
          service: service,
          onRequireAuth: widget.onRequireAuth,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final ctrl = widget.controller;
        if (_searchCtrl.text != ctrl.searchQuery &&
            !FocusScope.of(context).hasFocus) {
          _searchCtrl.text = ctrl.searchQuery;
        }

        final results = ctrl.filteredServices;
        final hasActiveFilter = ctrl.searchQuery.trim().isNotEmpty ||
            ctrl.selectedCategory != null ||
            ctrl.selectedCity != null ||
            ctrl.priceBand != 'All';

        return ProviderResponsiveBody(
          child: Column(
            children: [
              // ── Filter Controls Header ───────────────────────────────────
              Container(
                margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                padding: const EdgeInsets.all(14),
                decoration: ProviderTheme.cardDecoration(radius: 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: _searchCtrl,
                      onChanged: ctrl.setSearchQuery,
                      decoration: InputDecoration(
                        hintText: 'Search by skill, title, provider, or city...',
                        hintStyle: const TextStyle(
                          color: ProviderTheme.muted,
                          fontSize: 13,
                        ),
                        prefixIcon: const Icon(
                          Icons.search_rounded,
                          color: ProviderTheme.primary,
                          size: 20,
                        ),
                        suffixIcon: ctrl.searchQuery.isNotEmpty
                            ? IconButton(
                                onPressed: () {
                                  _searchCtrl.clear();
                                  ctrl.setSearchQuery('');
                                },
                                icon: const Icon(Icons.close, size: 18),
                              )
                            : null,
                        filled: true,
                        fillColor: const Color(0xFFF8FAFC),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide:
                              const BorderSide(color: ProviderTheme.border),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide:
                              const BorderSide(color: ProviderTheme.border),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    // Category Chips
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: ChoiceChip(
                              label: const Text('All Categories'),
                              selected: ctrl.selectedCategory == null,
                              selectedColor: ProviderTheme.primary,
                              labelStyle: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: ctrl.selectedCategory == null
                                    ? Colors.white
                                    : ProviderTheme.ink,
                              ),
                              onSelected: (_) => ctrl.setCategory(null),
                            ),
                          ),
                          ...CustomerSkillCategories.all.map((cat) {
                            final selected = ctrl.selectedCategory == cat;
                            return Padding(
                              padding: const EdgeInsets.only(right: 6),
                              child: ChoiceChip(
                                label: Text(cat),
                                selected: selected,
                                selectedColor: ProviderTheme.primary,
                                labelStyle: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: selected
                                      ? Colors.white
                                      : ProviderTheme.ink,
                                ),
                                onSelected: (_) =>
                                    ctrl.setCategory(selected ? null : cat),
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    // City & Price Dropdown Filters
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String?>(
                            initialValue: ctrl.selectedCity,
                            isDense: true,
                            isExpanded: true,
                            decoration: _filterDropdownDecoration('City'),
                            items: <DropdownMenuItem<String?>>[
                              const DropdownMenuItem<String?>(
                                value: null,
                                child: Text(
                                  'All Cities',
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              ...ctrl.availableCities.map(
                                (c) => DropdownMenuItem<String?>(
                                  value: c,
                                  child: Text(
                                    c,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ),
                            ],
                            onChanged: ctrl.setCity,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            initialValue: ctrl.priceBand,
                            isDense: true,
                            isExpanded: true,
                            decoration: _filterDropdownDecoration('Price'),
                            items: _priceBands
                                .map(
                                  (band) => DropdownMenuItem<String>(
                                    value: band,
                                    child: Text(
                                      band == 'All' ? 'All Prices' : 'PKR $band',
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: (v) {
                              if (v != null) ctrl.setPriceBand(v);
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // ── Count & Clear Row ────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${results.length} service${results.length == 1 ? '' : 's'} found',
                      style: const TextStyle(
                        color: ProviderTheme.muted,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (hasActiveFilter)
                      TextButton(
                        onPressed: () {
                          _searchCtrl.clear();
                          ctrl.resetFilters();
                        },
                        style: TextButton.styleFrom(
                          minimumSize: const Size(0, 32),
                          foregroundColor: ProviderTheme.primary,
                        ),
                        child: const Text('Clear Filters'),
                      ),
                  ],
                ),
              ),

              // ── Filtered Service Cards ───────────────────────────────────
              Expanded(
                child: results.isEmpty
                    ? ListView(
                        padding: const EdgeInsets.all(16),
                        children: [
                          if (hasActiveFilter)
                            ProviderEmptyState(
                              icon: Icons.filter_alt_off_outlined,
                              title: 'No matching services',
                              subtitle:
                                  'Try changing your category, city, or price filter.',
                              actionLabel: 'Reset Filters',
                              onAction: () {
                                _searchCtrl.clear();
                                ctrl.resetFilters();
                              },
                            )
                          else
                            const ProviderEmptyState(
                              icon: Icons.design_services_outlined,
                              title: 'No services added yet',
                              subtitle:
                                  'Categories are listed above. Services will appear here once added.',
                            ),
                        ],
                      )
                    : LayoutBuilder(
                        builder: (context, constraints) {
                          final crossCount =
                              constraints.maxWidth >= 720 ? 3 : 1;
                          if (crossCount == 1) {
                            return ListView.separated(
                              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                              itemCount: results.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 12),
                              itemBuilder: (context, i) => CustomerServiceCard(
                                service: results[i],
                                onTap: () => _openDetail(results[i]),
                              ),
                            );
                          }
                          return GridView.builder(
                            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 3,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 12,
                              mainAxisExtent: 268,
                            ),
                            itemCount: results.length,
                            itemBuilder: (context, i) => CustomerServiceCard(
                              service: results[i],
                              onTap: () => _openDetail(results[i]),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  InputDecoration _filterDropdownDecoration(String label) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: const Color(0xFFF8FAFC),
      contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: ProviderTheme.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: ProviderTheme.border),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../models/demo_listing.dart';
import '../repositories/demo_catalog.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/listing_card.dart';

/// Home screen dashboard for SpareSwap:
/// Search by part name/number, vehicle selector, nearby-area filters,
/// categories, and recently listed (clearly labeled fictional) parts.
class MarketplaceDashboardScreen extends StatefulWidget {
  const MarketplaceDashboardScreen({super.key});

  @override
  State<MarketplaceDashboardScreen> createState() =>
      _MarketplaceDashboardScreenState();
}

class _MarketplaceDashboardScreenState
    extends State<MarketplaceDashboardScreen> {
  final TextEditingController _searchController = TextEditingController();

  String _searchQuery = '';
  String _selectedVehicle = 'all'; // 'all', 'car', 'bike'
  String _selectedArea = 'All Areas';
  String _selectedCategory = 'All';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<DemoListing> get _filteredListings {
    final query = _searchQuery.trim().toLowerCase();
    final items = DemoCatalog.listings.where((item) {
      if (query.isNotEmpty) {
        final matchesName = item.title.toLowerCase().contains(query);
        final matchesPartNo = item.partNumber.toLowerCase().contains(query);
        final matchesFitment =
            item.vehicleFitment.toLowerCase().contains(query);
        if (!matchesName && !matchesPartNo && !matchesFitment) return false;
      }
      if (_selectedVehicle != 'all' && item.vehicleType != _selectedVehicle) {
        return false;
      }
      if (_selectedArea != 'All Areas' && item.locality != _selectedArea) {
        return false;
      }
      if (_selectedCategory != 'All' && item.category != _selectedCategory) {
        return false;
      }
      return true;
    }).toList();

    items.sort((a, b) => b.listedAt.compareTo(a.listedAt));
    return items;
  }

  void _clearFilters() {
    setState(() {
      _searchController.clear();
      _searchQuery = '';
      _selectedVehicle = 'all';
      _selectedArea = 'All Areas';
      _selectedCategory = 'All';
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final results = _filteredListings;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        // Clear fictional demo listings banner
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: colorScheme.secondaryContainer,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Icon(
                Icons.info_outline_rounded,
                size: 20,
                color: colorScheme.onSecondaryContainer,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Demo Mode: Fictional sample listings for local preview.',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: colorScheme.onSecondaryContainer,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Search by part name or number
        TextField(
          controller: _searchController,
          onChanged: (value) => setState(() => _searchQuery = value),
          decoration: InputDecoration(
            hintText: 'Search by part name or number (e.g. BRK-I20-104)',
            prefixIcon: const Icon(Icons.search_rounded),
            suffixIcon: _searchQuery.isNotEmpty
                ? IconButton(
                    tooltip: 'Clear search',
                    onPressed: () {
                      _searchController.clear();
                      setState(() => _searchQuery = '');
                    },
                    icon: const Icon(Icons.close_rounded),
                  )
                : null,
          ),
        ),
        const SizedBox(height: 14),

        // Vehicle selection
        SegmentedButton<String>(
          segments: const [
            ButtonSegment(
              value: 'all',
              label: Text('All Vehicles'),
              icon: Icon(Icons.apps_rounded),
            ),
            ButtonSegment(
              value: 'car',
              label: Text('Cars'),
              icon: Icon(Icons.directions_car_rounded),
            ),
            ButtonSegment(
              value: 'bike',
              label: Text('Bikes'),
              icon: Icon(Icons.two_wheeler_rounded),
            ),
          ],
          selected: {_selectedVehicle},
          onSelectionChanged: (selection) {
            setState(() => _selectedVehicle = selection.first);
          },
        ),
        const SizedBox(height: 16),

        // Nearby-area filters
        Text(
          'Nearby Areas',
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 44,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: DemoCatalog.areas.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final area = DemoCatalog.areas[index];
              final selected = _selectedArea == area;
              return FilterChip(
                label: Text(area),
                selected: selected,
                onSelected: (_) => setState(() => _selectedArea = area),
              );
            },
          ),
        ),
        const SizedBox(height: 16),

        // Category filters
        Text(
          'Categories',
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 44,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: DemoCatalog.categories.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final category = DemoCatalog.categories[index];
              final selected = _selectedCategory == category;
              return ChoiceChip(
                label: Text(category),
                selected: selected,
                onSelected: (_) => setState(() => _selectedCategory = category),
              );
            },
          ),
        ),
        const SizedBox(height: 20),

        // Recently listed header
        Row(
          children: [
            Expanded(
              child: Text(
                'Recently Listed Parts',
                style: theme.textTheme.titleLarge,
              ),
            ),
            Text(
              '${results.length} found',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        if (results.isEmpty)
          EmptyStateView(
            icon: Icons.search_off_rounded,
            title: 'No matching parts found',
            message: 'Try a different part name, number, area, or category.',
            actionLabel: 'Clear Filters',
            onAction: _clearFilters,
          )
        else
          ...results.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ListingCard(
                    title: '${item.title} (${item.partNumber})',
                    priceInr: item.priceInr,
                    vehicleFitment: item.vehicleFitment,
                    condition: item.condition,
                    locality: 'Coimbatore, ${item.locality}',
                    vehicleType: item.vehicleType,
                    sellerRating: item.sellerRating,
                    reviewCount: item.reviewCount,
                    isSold: item.isSold,
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Fictional listing: ${item.partNumber} (${item.category})',
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

import 'package:flutter/material.dart';

import '../models/demo_listing.dart';
import '../utils/currency_formatter.dart';
import '../widgets/condition_badge.dart';
import '../widgets/rating_stars.dart';

/// Displays full details for a SpareSwap part listing.
/// Clearly separates verified catalog information from unverified seller claims.
class ListingDetailScreen extends StatefulWidget {
  const ListingDetailScreen({
    super.key,
    required this.listing,
  });

  final DemoListing listing;

  @override
  State<ListingDetailScreen> createState() => _ListingDetailScreenState();
}

class _ListingDetailScreenState extends State<ListingDetailScreen> {
  final PageController _pageController = PageController();
  int _currentPhotoIndex = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final item = widget.listing;
    final slides = ['Front view', 'Part label view', 'Mounting points'];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Listing Details'),
        actions: [
          if (item.isFictional)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Center(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: colorScheme.secondaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'FICTIONAL DEMO',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colorScheme.onSecondaryContainer,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 100),
        children: [
          // Photo gallery
          SizedBox(
            height: 240,
            child: Stack(
              children: [
                PageView.builder(
                  controller: _pageController,
                  itemCount: slides.length,
                  onPageChanged: (i) => setState(() => _currentPhotoIndex = i),
                  itemBuilder: (context, index) {
                    return Container(
                      color: colorScheme.primaryContainer
                          .withValues(alpha: 0.4 + (index * 0.1)),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            item.vehicleType == 'bike'
                                ? Icons.two_wheeler_rounded
                                : Icons.directions_car_filled_rounded,
                            size: 64,
                            color: colorScheme.primary,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${slides[index]} (demo photo ${index + 1}/${slides.length})',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colorScheme.onPrimaryContainer,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                Positioned(
                  bottom: 12,
                  left: 0,
                  right: 0,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(slides.length, (i) {
                      final active = i == _currentPhotoIndex;
                      return Container(
                        width: active ? 20 : 8,
                        height: 8,
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        decoration: BoxDecoration(
                          color: active
                              ? colorScheme.primary
                              : colorScheme.onSurfaceVariant
                                  .withValues(alpha: 0.4),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      );
                    }),
                  ),
                ),
                if (item.isSold)
                  Positioned(
                    top: 12,
                    left: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: colorScheme.error,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'SOLD',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: colorScheme.onError,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title & Price
                Text(
                  item.title,
                  style: theme.textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text(
                      CurrencyFormatter.formatInr(item.priceInr),
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.w800,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    const SizedBox(width: 12),
                    ConditionBadge(condition: item.condition),
                  ],
                ),
                const SizedBox(height: 16),

                // Verified Information card
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.verified_rounded,
                              size: 20,
                              color: colorScheme.primary,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Verified Information',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Cross-checked against the SpareSwap catalog schema.',
                          style: theme.textTheme.bodySmall,
                        ),
                        const Divider(height: 20),
                        _DetailRow(
                          label: 'Manufacturer Part No.',
                          value: item.partNumber,
                        ),
                        _DetailRow(
                          label: 'Compatible Models',
                          value: item.vehicleFitment,
                        ),
                        _DetailRow(
                          label: 'Category',
                          value: item.category,
                        ),
                        _DetailRow(
                          label: 'Pickup Area',
                          value: 'Coimbatore, ${item.locality}',
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Seller Claims card (explicitly distinguished)
                Card(
                  color: colorScheme.surfaceContainerLow,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.person_search_rounded,
                              size: 20,
                              color: colorScheme.secondary,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Seller Claims (Unverified)',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Provided directly by the seller. Inspect in person before pickup payment.',
                          style: theme.textTheme.bodySmall,
                        ),
                        const Divider(height: 20),
                        const _DetailRow(
                          label: 'Usage Note',
                          value: 'Removed from a working vehicle after upgrade.',
                        ),
                        const _DetailRow(
                          label: 'Warranty Claim',
                          value: '7-day seller replacement promise (unverified).',
                        ),
                        const _DetailRow(
                          label: 'Inspection',
                          value: 'Buyer welcome to check fitment at pickup.',
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Seller rating card
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: colorScheme.primaryContainer,
                          child: Icon(
                            Icons.storefront_rounded,
                            color: colorScheme.onPrimaryContainer,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Local Demo Seller',
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 4),
                              RatingStars(
                                averageRating: item.sellerRating,
                                reviewCount: item.reviewCount,
                                compact: false,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: FilledButton.icon(
            onPressed: item.isSold
                ? null
                : () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Pickup request flow for ${item.partNumber} comes in the next milestone.',
                        ),
                      ),
                    );
                  },
            icon: const Icon(Icons.event_available_rounded),
            label: Text(item.isSold ? 'Part Sold' : 'Request Pickup'),
          ),
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

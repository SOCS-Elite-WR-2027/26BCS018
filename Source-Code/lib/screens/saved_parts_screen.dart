import 'package:flutter/material.dart';

import '../repositories/demo_catalog.dart';
import '../widgets/async_state_view.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/listing_card.dart';
import 'listing_detail_screen.dart';

/// Saved parts screen with previewable loading, empty, offline, and error states.
class SavedPartsScreen extends StatefulWidget {
  const SavedPartsScreen({super.key});

  @override
  State<SavedPartsScreen> createState() => _SavedPartsScreenState();
}

class _SavedPartsScreenState extends State<SavedPartsScreen> {
  ScreenUiState _uiState = ScreenUiState.ready;

  @override
  Widget build(BuildContext context) {
    final saved = DemoCatalog.listings.take(2).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        UiStatePreviewBar(
          selected: _uiState,
          onChanged: (s) => setState(() => _uiState = s),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: switch (_uiState) {
            ScreenUiState.loading =>
              const LoadingStateView(message: 'Loading saved parts...'),
            ScreenUiState.empty => const EmptyStateView(
                icon: Icons.bookmark_border_rounded,
                title: 'No Saved Parts',
                message: 'Bookmark spare parts while browsing to find them here.',
              ),
            ScreenUiState.offline => OfflineStateView(
                onRetry: () => setState(() => _uiState = ScreenUiState.ready),
              ),
            ScreenUiState.error => ErrorStateView(
                message: 'Unable to load saved listings right now.',
                onRetry: () => setState(() => _uiState = ScreenUiState.ready),
              ),
            ScreenUiState.ready => ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: saved.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final item = saved[index];
                  return ListingCard(
                    title: '${item.title} (${item.partNumber})',
                    priceInr: item.priceInr,
                    vehicleFitment: item.vehicleFitment,
                    condition: item.condition,
                    locality: 'Coimbatore, ${item.locality}',
                    vehicleType: item.vehicleType,
                    sellerRating: item.sellerRating,
                    reviewCount: item.reviewCount,
                    isSold: item.isSold,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => ListingDetailScreen(listing: item),
                      ),
                    ),
                  );
                },
              ),
          },
        ),
      ],
    );
  }
}

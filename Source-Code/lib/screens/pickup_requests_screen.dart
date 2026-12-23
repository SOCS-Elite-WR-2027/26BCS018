import 'package:flutter/material.dart';

import '../utils/currency_formatter.dart';
import '../widgets/async_state_view.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/pickup_status_chip.dart';

/// Pickup requests screen demonstrating ready, loading, empty, offline, and error states.
class PickupRequestsScreen extends StatefulWidget {
  const PickupRequestsScreen({super.key});

  @override
  State<PickupRequestsScreen> createState() => _PickupRequestsScreenState();
}

class _PickupRequestsScreenState extends State<PickupRequestsScreen> {
  ScreenUiState _uiState = ScreenUiState.ready;

  static const _requests = [
    (
      part: 'Hyundai i20 Front Brake Pad Set',
      partNo: 'BRK-I20-104',
      price: 1850,
      area: 'Peelamedu',
      slot: 'Tomorrow • 10:00 AM – 12:00 PM',
      status: 'confirmed',
    ),
    (
      part: 'Royal Enfield Classic 350 Silencer',
      partNo: 'EXH-RE350-209',
      price: 3200,
      area: 'Gandhipuram',
      slot: 'Fri • 4:00 PM – 6:00 PM',
      status: 'pending',
    ),
    (
      part: 'Honda Activa 6G Front Fender Panel',
      partNo: 'BDY-ACT-402',
      price: 950,
      area: 'Saibaba Colony',
      slot: 'Last week • Completed',
      status: 'completed',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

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
              const LoadingStateView(message: 'Loading pickup requests...'),
            ScreenUiState.empty => const EmptyStateView(
                icon: Icons.event_busy_outlined,
                title: 'No Pickup Requests',
                message: 'Request a pickup from any listing to coordinate locally.',
              ),
            ScreenUiState.offline => OfflineStateView(
                onRetry: () => setState(() => _uiState = ScreenUiState.ready),
              ),
            ScreenUiState.error => ErrorStateView(
                message: 'Could not refresh pickup requests.',
                onRetry: () => setState(() => _uiState = ScreenUiState.ready),
              ),
            ScreenUiState.ready => ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: _requests.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final req = _requests[index];
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              PickupStatusChip(status: req.status),
                              const Spacer(),
                              Text(
                                CurrencyFormatter.formatInr(req.price),
                                style: theme.textTheme.titleMedium?.copyWith(
                                  color: colorScheme.primary,
                                  fontWeight: FontWeight.w800,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            req.part,
                            style: theme.textTheme.titleMedium,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${req.partNo} • Coimbatore, ${req.area}',
                            style: theme.textTheme.bodySmall,
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Icon(
                                Icons.schedule_rounded,
                                size: 15,
                                color: colorScheme.onSurfaceVariant,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                req.slot,
                                style: theme.textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ],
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

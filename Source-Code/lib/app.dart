import 'package:flutter/material.dart';

import 'theme/app_theme.dart';
import 'widgets/listing_card.dart';
import 'widgets/pickup_status_chip.dart';

class SpareSwapApp extends StatefulWidget {
  const SpareSwapApp({super.key});

  @override
  State<SpareSwapApp> createState() => _SpareSwapAppState();
}

class _SpareSwapAppState extends State<SpareSwapApp> {
  ThemeMode _themeMode = ThemeMode.light;

  void _toggleTheme() {
    setState(() {
      _themeMode =
          _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SpareSwap',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: _themeMode,
      home: DesignSystemPreviewScreen(
        isDarkMode: _themeMode == ThemeMode.dark,
        onToggleTheme: _toggleTheme,
      ),
    );
  }
}

class DesignSystemPreviewScreen extends StatelessWidget {
  const DesignSystemPreviewScreen({
    super.key,
    required this.isDarkMode,
    required this.onToggleTheme,
  });

  final bool isDarkMode;
  final VoidCallback onToggleTheme;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('SpareSwap'),
        actions: [
          IconButton(
            tooltip: isDarkMode ? 'Switch to light theme' : 'Switch to dark theme',
            onPressed: onToggleTheme,
            icon: Icon(
              isDarkMode ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Featured Spare Parts',
            style: theme.textTheme.headlineSmall,
          ),
          const SizedBox(height: 4),
          Text(
            'Accessible Material 3 cards, INR pricing, and consistent themes.',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 16),
          ListingCard(
            title: 'Hyundai i20 Front Brake Pad Set (OEM)',
            priceInr: 1850,
            vehicleFitment: 'Hyundai i20 • 2018–2023 • Car',
            condition: 'likeNew',
            locality: 'Coimbatore, Peelamedu',
            vehicleType: 'car',
            sellerRating: 4.8,
            reviewCount: 14,
            onTap: () {},
          ),
          const SizedBox(height: 12),
          ListingCard(
            title: 'Royal Enfield Classic 350 Silencer',
            priceInr: 3200,
            vehicleFitment: 'Royal Enfield Classic 350 • 2017–2022 • Bike',
            condition: 'good',
            locality: 'Coimbatore, Gandhipuram',
            vehicleType: 'bike',
            sellerRating: 4.5,
            reviewCount: 9,
            onTap: () {},
          ),
          const SizedBox(height: 12),
          ListingCard(
            title: 'Maruti Swift LED Headlight Assembly',
            priceInr: 4500,
            vehicleFitment: 'Maruti Swift • 2019–2024 • Car',
            condition: 'fair',
            locality: 'Coimbatore, RS Puram',
            vehicleType: 'car',
            sellerRating: 0,
            reviewCount: 0,
            isSold: true,
            onTap: () {},
          ),
          const SizedBox(height: 24),
          Text(
            'Pickup Status Chips',
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 10),
          const Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              PickupStatusChip(status: 'pending'),
              PickupStatusChip(status: 'confirmed'),
              PickupStatusChip(status: 'completed'),
              PickupStatusChip(status: 'declined'),
              PickupStatusChip(status: 'cancelled'),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Sell a Part'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.search_rounded),
                  label: const Text('Filter'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

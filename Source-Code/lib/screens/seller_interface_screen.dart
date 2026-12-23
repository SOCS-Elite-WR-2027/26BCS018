import 'package:flutter/material.dart';

import '../models/seller_listing_draft.dart';
import '../utils/currency_formatter.dart';
import '../widgets/condition_badge.dart';
import '../widgets/empty_state_view.dart';

/// Seller workspace tab supporting draft, edit, and delete actions.
class SellerInterfaceScreen extends StatefulWidget {
  const SellerInterfaceScreen({super.key});

  @override
  State<SellerInterfaceScreen> createState() => _SellerInterfaceScreenState();
}

class _SellerInterfaceScreenState extends State<SellerInterfaceScreen> {
  final List<SellerListingDraft> _items = [
    SellerListingDraft(
      id: 'sl-001',
      title: 'Honda City Rear Tail Lamp',
      partNumber: 'ELC-HCY-801',
      category: 'Electrical',
      vehicleType: 'car',
      make: 'Honda',
      model: 'City',
      yearRange: '2017–2021',
      priceInr: 2200,
      condition: 'good',
      knownDefects: 'Minor hairline scuff on lower corner.',
      availability: 'available',
      locality: 'Peelamedu',
      photoLabels: const ['Front view', 'Part label'],
      isDraft: false,
      updatedAt: DateTime(2026, 12, 23, 11, 0),
    ),
    SellerListingDraft(
      id: 'sl-002',
      title: 'Yamaha FZ-S Fuel Tank Cover',
      partNumber: 'BDY-FZS-112',
      category: 'Body',
      vehicleType: 'bike',
      make: 'Yamaha',
      model: 'FZ-S',
      yearRange: '2019–2023',
      priceInr: 1450,
      condition: 'fair',
      knownDefects: 'Light paint fade near cap.',
      availability: 'reserved',
      locality: 'Gandhipuram',
      photoLabels: const ['Top view'],
      isDraft: true,
      updatedAt: DateTime(2026, 12, 23, 12, 15),
    ),
  ];

  Future<void> _openForm([SellerListingDraft? existing]) async {
    final result = await Navigator.of(context).push<SellerListingDraft>(
      MaterialPageRoute(
        builder: (_) => SellerListingFormScreen(existing: existing),
      ),
    );
    if (result == null) return;

    setState(() {
      final index = _items.indexWhere((e) => e.id == result.id);
      if (index >= 0) {
        _items[index] = result;
      } else {
        _items.insert(0, result);
      }
    });
  }

  Future<void> _confirmDelete(SellerListingDraft item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Listing?'),
        content: Text('Remove "${item.title}" from your seller workspace?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      setState(() => _items.removeWhere((e) => e.id == item.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Seller Workspace', style: theme.textTheme.headlineSmall),
                  const SizedBox(height: 2),
                  Text(
                    'Manage drafts, edits, and availability.',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            FilledButton.icon(
              onPressed: () => _openForm(),
              icon: const Icon(Icons.add_rounded),
              label: const Text('New Listing'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (_items.isEmpty)
          EmptyStateView(
            icon: Icons.inventory_2_outlined,
            title: 'No seller listings yet',
            message: 'Create a listing or save a draft to get started.',
            actionLabel: 'Create Listing',
            onAction: () => _openForm(),
          )
        else
          ..._items.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: item.isDraft
                                  ? colorScheme.secondaryContainer
                                  : colorScheme.primaryContainer,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              item.isDraft ? 'DRAFT' : 'PUBLISHED',
                              style: theme.textTheme.labelSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: item.isDraft
                                    ? colorScheme.onSecondaryContainer
                                    : colorScheme.onPrimaryContainer,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            item.availability.toUpperCase(),
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            CurrencyFormatter.formatInr(item.priceInr),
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
                      Text(item.title, style: theme.textTheme.titleMedium),
                      const SizedBox(height: 4),
                      Text(
                        '${item.fitmentSummary} • ${item.partNumber}',
                        style: theme.textTheme.bodySmall,
                      ),
                      if (item.knownDefects.trim().isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(
                          'Defects: ${item.knownDefects}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          ConditionBadge(condition: item.condition),
                          const SizedBox(width: 8),
                          Text(
                            '${item.photoLabels.length} photo(s)',
                            style: theme.textTheme.bodySmall,
                          ),
                          const Spacer(),
                          OutlinedButton.icon(
                            onPressed: () => _openForm(item),
                            icon: const Icon(Icons.edit_outlined, size: 18),
                            label: const Text('Edit'),
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            tooltip: 'Delete listing',
                            onPressed: () => _confirmDelete(item),
                            icon: Icon(
                              Icons.delete_outline_rounded,
                              color: colorScheme.error,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Guided form for creating or editing a spare part listing or draft.
class SellerListingFormScreen extends StatefulWidget {
  const SellerListingFormScreen({super.key, this.existing});

  final SellerListingDraft? existing;

  @override
  State<SellerListingFormScreen> createState() =>
      _SellerListingFormScreenState();
}

class _SellerListingFormScreenState extends State<SellerListingFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _titleCtrl;
  late final TextEditingController _partNoCtrl;
  late final TextEditingController _makeCtrl;
  late final TextEditingController _modelCtrl;
  late final TextEditingController _yearCtrl;
  late final TextEditingController _priceCtrl;
  late final TextEditingController _defectsCtrl;
  late final TextEditingController _localityCtrl;

  late String _category;
  late String _vehicleType;
  late String _condition;
  late String _availability;
  late List<String> _photos;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _titleCtrl = TextEditingController(text: e?.title ?? '');
    _partNoCtrl = TextEditingController(text: e?.partNumber ?? '');
    _makeCtrl = TextEditingController(text: e?.make ?? '');
    _modelCtrl = TextEditingController(text: e?.model ?? '');
    _yearCtrl = TextEditingController(text: e?.yearRange ?? '');
    _priceCtrl = TextEditingController(
      text: e != null ? e.priceInr.toString() : '',
    );
    _defectsCtrl = TextEditingController(text: e?.knownDefects ?? '');
    _localityCtrl = TextEditingController(text: e?.locality ?? 'Peelamedu');

    _category = e?.category ?? 'Brakes';
    _vehicleType = e?.vehicleType ?? 'car';
    _condition = e?.condition ?? 'good';
    _availability = e?.availability ?? 'available';
    _photos = List<String>.from(e?.photoLabels ?? ['Front view']);
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _partNoCtrl.dispose();
    _makeCtrl.dispose();
    _modelCtrl.dispose();
    _yearCtrl.dispose();
    _priceCtrl.dispose();
    _defectsCtrl.dispose();
    _localityCtrl.dispose();
    super.dispose();
  }

  void _save({required bool asDraft}) {
    if (!asDraft && !(_formKey.currentState?.validate() ?? false)) return;

    final price = num.tryParse(_priceCtrl.text.trim()) ?? 0;
    final id = widget.existing?.id ??
        'sl-${DateTime.now().millisecondsSinceEpoch}';

    final item = SellerListingDraft(
      id: id,
      title: _titleCtrl.text.trim().isEmpty
          ? 'Untitled Draft Part'
          : _titleCtrl.text.trim(),
      partNumber: _partNoCtrl.text.trim().isEmpty
          ? 'DRAFT-000'
          : _partNoCtrl.text.trim(),
      category: _category,
      vehicleType: _vehicleType,
      make: _makeCtrl.text.trim().isEmpty ? 'Unknown' : _makeCtrl.text.trim(),
      model: _modelCtrl.text.trim().isEmpty ? 'Model' : _modelCtrl.text.trim(),
      yearRange:
          _yearCtrl.text.trim().isEmpty ? '2020–2024' : _yearCtrl.text.trim(),
      priceInr: price,
      condition: _condition,
      knownDefects: _defectsCtrl.text.trim(),
      availability: _availability,
      locality: _localityCtrl.text.trim().isEmpty
          ? 'Peelamedu'
          : _localityCtrl.text.trim(),
      photoLabels: _photos,
      isDraft: asDraft,
      updatedAt: DateTime.now(),
    );

    Navigator.of(context).pop(item);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.existing == null ? 'New Part Listing' : 'Edit Part Listing',
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
          children: [
            // Photo previews
            Text('Photo Previews', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            SizedBox(
              height: 88,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  ..._photos.asMap().entries.map((entry) {
                    final idx = entry.key;
                    final label = entry.value;
                    return Container(
                      width: 100,
                      margin: const EdgeInsets.only(right: 10),
                      decoration: BoxDecoration(
                        color: colorScheme.primaryContainer
                            .withValues(alpha: 0.45),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: colorScheme.outlineVariant),
                      ),
                      child: Stack(
                        children: [
                          Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.photo_outlined,
                                    color: colorScheme.primary),
                                const SizedBox(height: 4),
                                Text(
                                  label,
                                  style: theme.textTheme.labelSmall,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          Positioned(
                            top: 2,
                            right: 2,
                            child: InkWell(
                              onTap: () {
                                setState(() => _photos.removeAt(idx));
                              },
                              child: Icon(
                                Icons.cancel_rounded,
                                size: 18,
                                color: colorScheme.error,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                  InkWell(
                    onTap: () {
                      setState(() {
                        _photos.add('Photo ${_photos.length + 1}');
                      });
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      width: 100,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: colorScheme.primary),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.add_a_photo_outlined,
                              color: colorScheme.primary),
                          const SizedBox(height: 4),
                          Text('Add Photo', style: theme.textTheme.labelSmall),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _titleCtrl,
              decoration: const InputDecoration(labelText: 'Part Title *'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Enter a part title' : null,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _partNoCtrl,
                    decoration:
                        const InputDecoration(labelText: 'Part Number *'),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Enter part number'
                        : null,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _category,
                    decoration: const InputDecoration(labelText: 'Category'),
                    items: const [
                      DropdownMenuItem(value: 'Brakes', child: Text('Brakes')),
                      DropdownMenuItem(value: 'Engine', child: Text('Engine')),
                      DropdownMenuItem(
                          value: 'Electrical', child: Text('Electrical')),
                      DropdownMenuItem(value: 'Body', child: Text('Body')),
                      DropdownMenuItem(value: 'Tyres', child: Text('Tyres')),
                    ],
                    onChanged: (v) {
                      if (v != null) setState(() => _category = v);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            Text('Vehicle Fitment', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(
                    value: 'car',
                    label: Text('Car'),
                    icon: Icon(Icons.directions_car_rounded)),
                ButtonSegment(
                    value: 'bike',
                    label: Text('Bike'),
                    icon: Icon(Icons.two_wheeler_rounded)),
              ],
              selected: {_vehicleType},
              onSelectionChanged: (s) =>
                  setState(() => _vehicleType = s.first),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _makeCtrl,
                    decoration: const InputDecoration(labelText: 'Make *'),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Required' : null,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _modelCtrl,
                    decoration: const InputDecoration(labelText: 'Model *'),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Required' : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _yearCtrl,
              decoration:
                  const InputDecoration(labelText: 'Year Range (e.g. 2018–2023)'),
            ),
            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _priceCtrl,
                    keyboardType: TextInputType.number,
                    decoration:
                        const InputDecoration(labelText: 'Price (INR) *'),
                    validator: (v) {
                      final n = num.tryParse(v?.trim() ?? '');
                      if (n == null || n <= 0) return 'Enter a valid price';
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _condition,
                    decoration: const InputDecoration(labelText: 'Condition'),
                    items: const [
                      DropdownMenuItem(
                          value: 'likeNew', child: Text('Like New')),
                      DropdownMenuItem(value: 'good', child: Text('Good')),
                      DropdownMenuItem(value: 'fair', child: Text('Fair')),
                      DropdownMenuItem(
                          value: 'forParts', child: Text('For Parts')),
                    ],
                    onChanged: (v) {
                      if (v != null) setState(() => _condition = v);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _availability,
              decoration: const InputDecoration(labelText: 'Availability'),
              items: const [
                DropdownMenuItem(value: 'available', child: Text('Available')),
                DropdownMenuItem(value: 'reserved', child: Text('Reserved')),
                DropdownMenuItem(value: 'sold', child: Text('Sold')),
              ],
              onChanged: (v) {
                if (v != null) setState(() => _availability = v);
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _localityCtrl,
              decoration: const InputDecoration(labelText: 'Pickup Locality'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _defectsCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Known Defects (optional)',
                hintText: 'Scratches, missing clips, wear notes...',
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _save(asDraft: true),
                  child: const Text('Save Draft'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: () => _save(asDraft: false),
                  child: const Text('Publish'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

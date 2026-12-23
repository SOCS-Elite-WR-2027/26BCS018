import 'package:flutter/material.dart';

import '../models/vehicle_profile.dart';
import '../widgets/empty_state_view.dart';

/// Allows users to manage saved car and bike profiles.
/// Unknown year, variant, engine, or trim fields are explicitly kept as "Unknown".
class VehicleProfilesScreen extends StatefulWidget {
  const VehicleProfilesScreen({super.key});

  @override
  State<VehicleProfilesScreen> createState() => _VehicleProfilesScreenState();
}

class _VehicleProfilesScreenState extends State<VehicleProfilesScreen> {
  final List<VehicleProfile> _vehicles = [
    const VehicleProfile(
      id: 'vp-1',
      type: 'car',
      make: 'Hyundai',
      model: 'i20',
      year: 2021,
      variant: 'Sportz',
      engineDetails: '1.2L Petrol',
      trim: 'Hatchback',
    ),
    const VehicleProfile(
      id: 'vp-2',
      type: 'bike',
      make: 'Royal Enfield',
      model: 'Classic 350',
      year: 2019,
      engineDetails: '349cc',
      // variant and trim intentionally unknown
    ),
  ];

  String? _activeId = 'vp-1';

  Future<void> _openAddDialog() async {
    final added = await Navigator.of(context).push<VehicleProfile>(
      MaterialPageRoute(builder: (_) => const _AddVehicleProfileScreen()),
    );
    if (added == null) return;
    setState(() {
      _vehicles.insert(0, added);
      _activeId = added.id;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Vehicle Profiles'),
      ),
      body: _vehicles.isEmpty
          ? EmptyStateView(
              icon: Icons.directions_car_outlined,
              title: 'No Saved Vehicles',
              message:
                  'Add a car or bike profile to check compatible spare parts faster.',
              actionLabel: 'Add Vehicle',
              onAction: _openAddDialog,
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
              itemCount: _vehicles.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final v = _vehicles[index];
                final isActive = v.id == _activeId;
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: isActive
                                  ? colorScheme.primaryContainer
                                  : colorScheme.surfaceContainerHighest,
                              child: Icon(
                                v.type == 'bike'
                                    ? Icons.two_wheeler_rounded
                                    : Icons.directions_car_rounded,
                                color: isActive
                                    ? colorScheme.onPrimaryContainer
                                    : colorScheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${v.make} ${v.model}',
                                    style: theme.textTheme.titleMedium,
                                  ),
                                  Text(
                                    '${v.type == 'bike' ? 'Bike' : 'Car'} • Year: ${v.yearLabel}',
                                    style: theme.textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            if (isActive)
                              Chip(
                                label: const Text('Active'),
                                backgroundColor: colorScheme.primaryContainer,
                              )
                            else
                              TextButton(
                                onPressed: () =>
                                    setState(() => _activeId = v.id),
                                child: const Text('Set Active'),
                              ),
                          ],
                        ),
                        const Divider(height: 18),
                        Wrap(
                          spacing: 16,
                          runSpacing: 6,
                          children: [
                            Text(
                              'Variant: ${v.variantLabel}',
                              style: theme.textTheme.bodySmall,
                            ),
                            Text(
                              'Engine: ${v.engineLabel}',
                              style: theme.textTheme.bodySmall,
                            ),
                            Text(
                              'Trim: ${v.trimLabel}',
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton.icon(
                            onPressed: () {
                              setState(() {
                                _vehicles.removeWhere((x) => x.id == v.id);
                                if (_activeId == v.id) {
                                  _activeId = _vehicles.isNotEmpty
                                      ? _vehicles.first.id
                                      : null;
                                }
                              });
                            },
                            icon: Icon(
                              Icons.delete_outline_rounded,
                              size: 18,
                              color: colorScheme.error,
                            ),
                            label: Text(
                              'Remove',
                              style: TextStyle(color: colorScheme.error),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddDialog,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Vehicle'),
      ),
    );
  }
}

class _AddVehicleProfileScreen extends StatefulWidget {
  const _AddVehicleProfileScreen();

  @override
  State<_AddVehicleProfileScreen> createState() =>
      _AddVehicleProfileScreenState();
}

class _AddVehicleProfileScreenState extends State<_AddVehicleProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _makeCtrl = TextEditingController();
  final _modelCtrl = TextEditingController();
  final _yearCtrl = TextEditingController();
  final _variantCtrl = TextEditingController();
  final _engineCtrl = TextEditingController();
  final _trimCtrl = TextEditingController();

  String _type = 'car';
  bool _yearUnknown = false;

  @override
  void dispose() {
    _makeCtrl.dispose();
    _modelCtrl.dispose();
    _yearCtrl.dispose();
    _variantCtrl.dispose();
    _engineCtrl.dispose();
    _trimCtrl.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    int? parsedYear;
    if (!_yearUnknown && _yearCtrl.text.trim().isNotEmpty) {
      parsedYear = int.tryParse(_yearCtrl.text.trim());
    }

    final profile = VehicleProfile(
      id: 'vp-${DateTime.now().millisecondsSinceEpoch}',
      type: _type,
      make: _makeCtrl.text.trim(),
      model: _modelCtrl.text.trim(),
      year: parsedYear,
      variant: _variantCtrl.text.trim().isEmpty
          ? null
          : _variantCtrl.text.trim(),
      engineDetails:
          _engineCtrl.text.trim().isEmpty ? null : _engineCtrl.text.trim(),
      trim: _trimCtrl.text.trim().isEmpty ? null : _trimCtrl.text.trim(),
    );

    Navigator.of(context).pop(profile);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Add Vehicle Profile')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
          children: [
            Text(
              'Leave any optional field blank if unknown — SpareSwap will not guess.',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 14),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(
                  value: 'car',
                  label: Text('Car'),
                  icon: Icon(Icons.directions_car_rounded),
                ),
                ButtonSegment(
                  value: 'bike',
                  label: Text('Bike'),
                  icon: Icon(Icons.two_wheeler_rounded),
                ),
              ],
              selected: {_type},
              onSelectionChanged: (s) => setState(() => _type = s.first),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _makeCtrl,
              decoration: const InputDecoration(labelText: 'Make *'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Enter make' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _modelCtrl,
              decoration: const InputDecoration(labelText: 'Model *'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Enter model' : null,
            ),
            const SizedBox(height: 12),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Year unknown'),
              value: _yearUnknown,
              onChanged: (v) => setState(() {
                _yearUnknown = v ?? false;
                if (_yearUnknown) _yearCtrl.clear();
              }),
            ),
            TextFormField(
              controller: _yearCtrl,
              enabled: !_yearUnknown,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Year (optional)',
                hintText: 'e.g. 2021',
              ),
              validator: (v) {
                if (_yearUnknown || v == null || v.trim().isEmpty) return null;
                final y = int.tryParse(v.trim());
                if (y == null || y < 1980 || y > 2030) {
                  return 'Enter a year between 1980 and 2030';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _variantCtrl,
              decoration: const InputDecoration(
                labelText: 'Variant (optional)',
                hintText: 'Leave blank if unknown',
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _engineCtrl,
              decoration: const InputDecoration(
                labelText: 'Engine Details (optional)',
                hintText: 'e.g. 1.2L Petrol, 349cc',
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _trimCtrl,
              decoration: const InputDecoration(
                labelText: 'Trim (optional)',
                hintText: 'Leave blank if unknown',
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: FilledButton(
            onPressed: _save,
            child: const Text('Save Vehicle Profile'),
          ),
        ),
      ),
    );
  }
}

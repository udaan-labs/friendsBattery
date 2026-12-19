import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:friends_battery_api/friends_battery_api.dart';

import '../../../../shared/providers/auth_provider.dart';
import '../../../../shared/utils/app_formatters.dart';
import '../../../admin/locations/providers/locations_providers.dart';

/// Location/shop picker shown only to SUPER_ADMIN and ADMIN on billing screens.
/// Sellers and employees never see this widget; backend ignores client location_id for them.
class BillLocationPicker extends ConsumerWidget {
  const BillLocationPicker({
    super.key,
    required this.selectedLocationId,
    required this.onChanged,
  });

  final int? selectedLocationId;
  final ValueChanged<int?> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final role = ref.watch(authProvider).role;
    final isSuperAdmin = role == UserRole.superAdmin;
    final isAdmin = role == UserRole.admin;
    if (!isSuperAdmin && !isAdmin) return const SizedBox.shrink();

    final locationsAsync = ref.watch(allLocationsProvider);
    final cs = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: locationsAsync.when(
        loading: () => const InputDecorator(
          decoration: InputDecoration(labelText: 'Shop / Location'),
          child: SizedBox(
            height: 20,
            child: Align(
              alignment: Alignment.centerLeft,
              child: SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          ),
        ),
        error: (e, _) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Could not load shops: ${friendlyError(e)}',
              style: TextStyle(color: cs.error, fontSize: 12),
            ),
            TextButton(
              onPressed: () => ref.invalidate(allLocationsProvider),
              child: const Text('Retry'),
            ),
          ],
        ),
        data: (locations) {
          final validValue = locations.any((l) => l.id == selectedLocationId)
              ? selectedLocationId
              : null;

          final items = <DropdownMenuItem<int?>>[
            if (!isSuperAdmin)
              const DropdownMenuItem<int?>(
                value: null,
                child: Text('My stock (default)'),
              ),
            for (final loc in locations)
              if (loc.id != null)
                DropdownMenuItem<int?>(
                  value: loc.id,
                  child: Text(
                    _label(loc),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
          ];

          return DropdownButtonFormField<int?>(
            key: ValueKey('bill_loc_${validValue ?? "none"}_${locations.length}'),
            initialValue: validValue,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: isSuperAdmin ? 'Shop / Location *' : 'Shop / Location',
              prefixIcon: const Icon(Icons.storefront_outlined),
              hintText: isSuperAdmin ? 'Select a shop' : 'Use my stock',
            ),
            items: items,
            onChanged: onChanged,
            validator: isSuperAdmin
                ? (v) => v == null ? 'Please select a shop' : null
                : null,
          );
        },
      ),
    );
  }

  static String _label(LocationItem loc) {
    final name = (loc.name ?? '').trim();
    final type = loc.type == LocationItemTypeEnum.WAREHOUSE ? 'Warehouse' : 'Shop';
    if (name.isEmpty) return '${loc.code ?? 'LOC'} ($type)';
    return '$name ($type)';
  }
}

/// Resolves display label for a selected location id from cached provider data.
String? resolveSelectedLocationName(WidgetRef ref, int? locationId) {
  if (locationId == null) return null;
  final locs = ref.read(allLocationsProvider).valueOrNull;
  if (locs == null) return null;
  for (final l in locs) {
    if (l.id == locationId) return l.name;
  }
  return null;
}

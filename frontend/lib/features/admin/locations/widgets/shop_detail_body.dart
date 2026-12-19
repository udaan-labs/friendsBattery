import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:friends_battery_api/friends_battery_api.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/providers/auth_provider.dart';
import '../../../../shared/utils/app_formatters.dart';
import '../../../shared/inventory/providers/inventory_provider.dart';
import '../../../shared/staff/providers/staff_providers.dart';
import '../../../shared/staff/widgets/staff_member_group.dart';
import '../../accounts/providers/accounts_providers.dart';
import '../../accounts/widgets/change_role_dialog.dart';
import '../../sellers/widgets/change_password_dialog.dart';
import 'location_header_card.dart';
import 'location_staff_actions.dart';
import 'location_stock_section.dart';

/// Shop: header + seller/employee + stock.
class ShopDetailBody extends ConsumerWidget {
  const ShopDetailBody({
    super.key,
    required this.locationId,
    this.cached,
  });

  final int locationId;
  final LocationItem? cached;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final role = ref.watch(authProvider).role;
    final isSuperAdmin = role == UserRole.superAdmin;
    final isAdmin = role == UserRole.admin || isSuperAdmin;
    final canMove = isAdmin;
    final staffAsync = ref.watch(locationStaffProvider(locationId));

    return RefreshIndicator(
      onRefresh: () async {
        await Future.wait([
          ref.refresh(locationStaffProvider(locationId).future),
          ref.refresh(locationInventoryProvider(locationId).future),
        ]);
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
        children: [
          LocationHeaderCard(
            staffLocation: staffAsync.valueOrNull?.location,
            cached: cached,
          ),
          if (isAdmin) ...[
            const SizedBox(height: 12),
            Card(
              elevation: 0,
              color: Theme.of(context).colorScheme.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(
                  color: Theme.of(context).colorScheme.outlineVariant,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilledButton.icon(
                      onPressed: () => context.push(
                        '/admin/create-bill?locationId=$locationId',
                      ),
                      icon: const Icon(Icons.receipt_long_outlined, size: 18),
                      label: const Text('Create Bill'),
                    ),
                    FilledButton.tonalIcon(
                      onPressed: () => context.push(
                        '/admin/service-bill?locationId=$locationId',
                      ),
                      icon: const Icon(Icons.build_circle_outlined, size: 18),
                      label: const Text('Service Bill'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => context.push(
                        '/admin/battery-rent?locationId=$locationId',
                      ),
                      icon: const Icon(Icons.battery_charging_full, size: 18),
                      label: const Text('Battery Rent'),
                    ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 16),
          staffAsync.when(
            loading: () => const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (e, _) => Column(
              children: [
                Text(friendlyError(e), textAlign: TextAlign.center),
                TextButton(
                  onPressed: () =>
                      ref.invalidate(locationStaffProvider(locationId)),
                  child: const Text('Retry'),
                ),
              ],
            ),
            data: (data) {
              final sellers = data.sellers?.toList() ?? [];
              final employees = data.employees?.toList() ?? [];
              final onToggle = isAdmin
                  ? (ShopStaffMember m, bool next) => setLocationStaffActive(
                        context,
                        ref,
                        locationId: locationId,
                        member: m,
                        isActive: next,
                      )
                  : null;
              final onMove = canMove
                  ? (ShopStaffMember m) => moveLocationEmployee(
                        context,
                        ref,
                        locationId: locationId,
                        member: m,
                      )
                  : null;
              final onChangePassword = isAdmin
                  ? (ShopStaffMember m) async {
                      if (m.id == null) return;
                      await ChangePasswordDialog.show(
                        context,
                        userId: m.id!,
                        userName: m.userName ?? 'Staff Member',
                        role: m.role?.name ?? 'Staff',
                      );
                    }
                  : null;
              final onChangeRole = isAdmin
                  ? (ShopStaffMember m) async {
                      if (m.id == null) return;
                      final changed = await ChangeRoleDialog.show(
                        context,
                        userId: m.id!,
                        userName: m.userName ?? 'Staff Member',
                        currentRole: m.role?.name ?? 'SELLER',
                        currentEmployeeRoleId: m.employeeRole?.id,
                      );
                      if (changed == true) {
                        ref.invalidate(locationStaffProvider(locationId));
                        ref.invalidate(accountsListProvider);
                      }
                    }
                  : null;
              return Column(
                children: [
                  StaffMemberGroup(
                    title: 'Sellers',
                    icon: Icons.storefront_rounded,
                    color: const Color(0xFF006B2C),
                    members: sellers,
                    emptyLabel: 'No seller at this shop',
                    showRoleChip: true,
                    addLabel: 'Add seller',
                    onAdd: () => context.push(
                      '/admin/add-seller?locationId=$locationId',
                    ),
                    onToggleActive: onToggle,
                    onMove: onMove,
                    onChangePassword: onChangePassword,
                    onChangeRole: onChangeRole,
                  ),
                  const SizedBox(height: 12),
                  StaffMemberGroup(
                    title: 'Employees',
                    icon: Icons.badge_rounded,
                    color: const Color(0xFF2563EB),
                    members: employees,
                    emptyLabel: 'No employees at this shop',
                    showRoleChip: true,
                    addLabel: 'Add',
                    onAdd: () => context.push(
                      '/admin/add-employee?locationId=$locationId',
                    ),
                    onToggleActive: onToggle,
                    onMove: onMove,
                    onChangePassword: onChangePassword,
                    onChangeRole: onChangeRole,
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 16),
          LocationStockSection(locationId: locationId),
        ],
      ),
    );
  }
}

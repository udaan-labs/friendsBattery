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
import '../providers/locations_providers.dart';
import 'location_header_card.dart';
import 'location_staff_actions.dart';
import 'location_stock_section.dart';
import 'warehouse_shops_section.dart';

/// Warehouse: header + team + shops + stock.
class WarehouseDetailBody extends ConsumerWidget {
  const WarehouseDetailBody({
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
        ref.invalidate(allLocationsProvider);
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
                        currentRole: m.role?.name ?? 'EMPLOYEE',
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
                  if (isSuperAdmin) ...[
                    StaffMemberGroup(
                      title: 'Admins',
                      icon: Icons.admin_panel_settings_outlined,
                      color: const Color(0xFF7C3AED),
                      members: data.admins?.toList() ?? [],
                      emptyLabel: 'No admin at this warehouse',
                      showRoleChip: true,
                      addLabel: 'Add admin',
                      onAdd: () => context.push(
                        '/admin/add-admin?locationId=$locationId',
                      ),
                      onToggleActive: onToggle,
                      onMove: onMove,
                      onChangePassword: onChangePassword,
                      onChangeRole: onChangeRole,
                    ),
                    const SizedBox(height: 12),
                  ],
                  StaffMemberGroup(
                    title: 'Employees',
                    icon: Icons.badge_rounded,
                    color: const Color(0xFF2563EB),
                    members: data.employees?.toList() ?? [],
                    emptyLabel: 'No employees at this warehouse',
                    showRoleChip: true,
                    addLabel: 'Add',
                    onAdd: isSuperAdmin
                        ? () => context.push(
                              '/admin/add-employee?locationId=$locationId',
                            )
                        : null,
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
          WarehouseShopsSection(warehouseId: locationId),
          const SizedBox(height: 16),
          LocationStockSection(locationId: locationId),
        ],
      ),
    );
  }
}

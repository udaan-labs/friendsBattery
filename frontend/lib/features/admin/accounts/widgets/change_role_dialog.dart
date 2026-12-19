import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/providers/auth_provider.dart';
import '../../../../shared/widgets/snackbar_helper.dart';
import '../../../shared/staff/providers/staff_providers.dart';
import '../providers/accounts_providers.dart';

/// M3 dialog to switch a user's system role.
/// Super Admin: ADMIN / SELLER / EMPLOYEE.
/// Admin: SELLER / EMPLOYEE only (backend enforces scope & privilege boundary).
class ChangeRoleDialog extends ConsumerStatefulWidget {
  const ChangeRoleDialog({
    super.key,
    required this.userId,
    required this.userName,
    required this.currentRole,
    this.currentEmployeeRoleId,
  });

  final int userId;
  final String userName;
  final String currentRole;
  final int? currentEmployeeRoleId;

  static Future<bool?> show(
    BuildContext context, {
    required int userId,
    required String userName,
    required String currentRole,
    int? currentEmployeeRoleId,
  }) =>
      showDialog<bool>(
        context: context,
        builder: (_) => ChangeRoleDialog(
          userId: userId,
          userName: userName,
          currentRole: currentRole,
          currentEmployeeRoleId: currentEmployeeRoleId,
        ),
      );

  @override
  ConsumerState<ChangeRoleDialog> createState() => _ChangeRoleDialogState();
}

class _ChangeRoleDialogState extends ConsumerState<ChangeRoleDialog> {
  late String _selectedRole;
  int? _selectedEmployeeRoleId;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _selectedRole = widget.currentRole;
    _selectedEmployeeRoleId = widget.currentEmployeeRoleId;
  }

  Future<void> _submit() async {
    if (_isSaving) return;
    setState(() => _isSaving = true);
    try {
      await ref.read(accountsRepositoryProvider).changeRole(
            id: widget.userId,
            role: _selectedRole,
            employeeRoleId:
                _selectedRole == 'EMPLOYEE' ? _selectedEmployeeRoleId : null,
          );
      if (!mounted) return;
      context.showSuccessSnackBar(
        'Updated ${widget.userName} to $_selectedRole',
      );
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      context.showFriendlyError(e);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSuperAdmin = ref.watch(authProvider).role == UserRole.superAdmin;
    final allowedRoles = isSuperAdmin
        ? const ['ADMIN', 'SELLER', 'EMPLOYEE']
        : const ['SELLER', 'EMPLOYEE'];
    final effectiveRole =
        allowedRoles.contains(_selectedRole) ? _selectedRole : allowedRoles.first;
    final cs = Theme.of(context).colorScheme;

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.manage_accounts_outlined, color: cs.primary, size: 22),
              const SizedBox(width: 8),
              const Text(
                'Change Role',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${widget.userName} · current: ${widget.currentRole}',
            style: TextStyle(
              fontSize: 13,
              color: cs.onSurfaceVariant,
              fontWeight: FontWeight.normal,
            ),
          ),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DropdownButtonFormField<String>(
            key: ValueKey('role_$effectiveRole'),
            initialValue: effectiveRole,
            decoration: const InputDecoration(labelText: 'New Role'),
            items: [
              for (final r in allowedRoles)
                DropdownMenuItem(value: r, child: Text(r)),
            ],
            onChanged: _isSaving
                ? null
                : (v) {
                    if (v == null) return;
                    setState(() {
                      _selectedRole = v;
                      if (v != 'EMPLOYEE') _selectedEmployeeRoleId = null;
                    });
                  },
          ),
          if (effectiveRole == 'EMPLOYEE') ...[
            const SizedBox(height: 14),
            ref.watch(employeeRolesProvider).when(
                  loading: () => const LinearProgressIndicator(),
                  error: (_, __) => const SizedBox.shrink(),
                  data: (roles) {
                    if (roles.isEmpty) return const SizedBox.shrink();
                    final validId = roles.any((r) => r.id == _selectedEmployeeRoleId)
                        ? _selectedEmployeeRoleId
                        : null;
                    return DropdownButtonFormField<int?>(
                      key: ValueKey('emp_role_${validId ?? "none"}'),
                      initialValue: validId,
                      decoration: const InputDecoration(
                        labelText: 'Job Title (optional)',
                      ),
                      items: [
                        const DropdownMenuItem<int?>(
                          value: null,
                          child: Text('None'),
                        ),
                        for (final r in roles)
                          if (r.id != null)
                            DropdownMenuItem<int?>(
                              value: r.id,
                              child: Text(r.name ?? 'Role #${r.id}'),
                            ),
                      ],
                      onChanged: _isSaving
                          ? null
                          : (v) => setState(() => _selectedEmployeeRoleId = v),
                    );
                  },
                ),
          ],
          if (widget.currentRole == 'EMPLOYEE' && effectiveRole != 'EMPLOYEE')
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(
                'Employee must be checked out first. Open sessions will be closed.',
                style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
              ),
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: _isSaving ? null : () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _isSaving
              ? null
              : () {
                  _selectedRole = effectiveRole;
                  _submit();
                },
          child: _isSaving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Text('Update Role'),
        ),
      ],
    );
  }
}

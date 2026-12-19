const bcrypt = require('bcrypt');
const usersRepository = require('./users.repository');
const authRepository = require('../auth/auth.repository');
const attendanceRepository = require('../attendance/attendance.repository');
const orgEventsRepository = require('../../shared/org-events.repository');
const ROLES = require('../../shared/constants/roles');
const { httpError } = require('../../shared/utils/http-error');
const { assertAccess } = require('../../shared/utils/access.util');

const STAFF_ROLES = new Set([ROLES.ADMIN, ROLES.SELLER, ROLES.EMPLOYEE]);

function mapAccount(u) {
  return {
    id: Number(u.id),
    user_id: u.userId,
    user_name: u.userName,
    role: u.role,
    is_active: u.isActive,
    location: u.location ? { name: u.location.name } : null,
  };
}

class UsersService {
  async listAccounts(role) {
    const users = await usersRepository.findAccounts(role);
    return users.map(mapAccount);
  }

  async setActive(actor, id, isActive) {
    const user = await usersRepository.findById(id);
    if (!user) throw httpError(404, 'User not found');
    if (Number(user.id) === Number(actor.id)) {
      throw httpError(403, 'Cannot change your own account');
    }
    if (!STAFF_ROLES.has(user.role)) {
      throw httpError(403, 'Cannot change this account');
    }
    assertAccess(actor, { kind: 'user', target: user });

    const updated = await usersRepository.setActive(id, isActive);

    if (isActive === false && user.role === ROLES.EMPLOYEE) {
      await authRepository.closeAllOpenEmployeeSessions(user.id);
    }

    await orgEventsRepository.create({
      action: isActive ? 'USER_ACTIVATED' : 'USER_DEACTIVATED',
      actorId: actor.id,
      entityType: 'USER',
      entityId: user.id,
      payload: { user_id: user.userId, role: user.role, is_active: isActive },
    });

    return {
      id: Number(updated.id),
      user_id: updated.userId,
      role: updated.role,
      is_active: updated.isActive,
    };
  }

  async changePassword(actor, id, newPassword) {
    const user = await usersRepository.findById(id);
    if (!user) throw httpError(404, 'User not found');
    if (Number(user.id) === Number(actor.id)) {
      throw httpError(403, 'Cannot change your own password here');
    }
    if (!STAFF_ROLES.has(user.role)) {
      throw httpError(403, 'Cannot change password for this account');
    }
    assertAccess(actor, { kind: 'user', target: user });

    const passwordHash = await bcrypt.hash(newPassword, 10);
    const updated = await usersRepository.updatePassword(id, passwordHash);

    await orgEventsRepository.create({
      action: 'USER_PASSWORD_CHANGED',
      actorId: actor.id,
      entityType: 'USER',
      entityId: user.id,
      payload: { user_id: user.userId, role: user.role },
    });

    return {
      id: Number(updated.id),
      user_id: updated.userId,
      role: updated.role,
    };
  }

  async changeRole(actor, id, { role: nextRole, employee_role_id: employeeRoleId }) {
    const user = await usersRepository.findById(id);
    if (!user) throw httpError(404, 'User not found');
    if (Number(user.id) === Number(actor.id)) {
      throw httpError(403, 'Cannot change your own role');
    }
    if (!STAFF_ROLES.has(user.role)) {
      throw httpError(403, 'Cannot change role for this account');
    }
    assertAccess(actor, { kind: 'user', target: user });

    // Regular ADMIN: only SELLER/EMPLOYEE under own scope (cannot promote/demote ADMIN).
    if (actor.role !== ROLES.SUPER_ADMIN) {
      if (user.role === ROLES.ADMIN || nextRole === ROLES.ADMIN) {
        throw httpError(403, 'Only Super Admin can assign or change ADMIN role');
      }
    }

    let nextEmployeeRoleId = null;
    if (nextRole === ROLES.EMPLOYEE && employeeRoleId != null) {
      const empRole = await usersRepository.findEmployeeRoleById(employeeRoleId);
      if (!empRole) {
        throw httpError(400, 'Selected employee job title not found');
      }
      nextEmployeeRoleId = BigInt(empRole.id);
    }

    if (user.role === ROLES.EMPLOYEE && nextRole !== ROLES.EMPLOYEE) {
      const open = await attendanceRepository.findOpenAttendance(user.id);
      if (open) {
        throw httpError(400, 'Check this employee out before changing their role');
      }
    }

    const updated = await usersRepository.updateRole(id, {
      role: nextRole,
      employeeRoleId: nextEmployeeRoleId,
    });

    if (user.role === ROLES.EMPLOYEE && nextRole !== ROLES.EMPLOYEE) {
      await authRepository.closeAllOpenEmployeeSessions(user.id);
    }

    await orgEventsRepository.create({
      action: 'USER_ROLE_CHANGED',
      actorId: actor.id,
      entityType: 'USER',
      entityId: user.id,
      payload: {
        user_id: user.userId,
        from_role: user.role,
        to_role: nextRole,
        employee_role_id:
          nextEmployeeRoleId != null ? Number(nextEmployeeRoleId) : null,
      },
    });

    return {
      id: Number(updated.id),
      user_id: updated.userId,
      role: updated.role,
      employee_role_id:
        updated.employeeRoleId != null ? Number(updated.employeeRoleId) : null,
    };
  }
}

module.exports = new UsersService();

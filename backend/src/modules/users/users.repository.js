const { prisma } = require('../../config/db');

const accountSelect = {
  id: true,
  userId: true,
  userName: true,
  role: true,
  isActive: true,
  location: { select: { name: true } },
};

class UsersRepository {
  findAccounts(role) {
    return prisma.user.findMany({
      where: { role },
      select: accountSelect,
      orderBy: { createdAt: 'desc' },
    });
  }

  findById(id) {
    return prisma.user.findUnique({
      where: { id: BigInt(id) },
      select: {
        id: true,
        userId: true,
        userName: true,
        role: true,
        isActive: true,
        parentId: true,
        locationId: true,
        employeeRoleId: true,
        location: {
          select: {
            id: true,
            name: true,
            warehouseId: true,
          },
        },
      },
    });
  }

  setActive(id, isActive) {
    return prisma.user.update({
      where: { id: BigInt(id) },
      data: { isActive },
      select: {
        id: true,
        userId: true,
        role: true,
        isActive: true,
      },
    });
  }

  findEmployeeRoleById(id) {
    return prisma.employeeRole.findUnique({
      where: { id: BigInt(id) },
      select: { id: true, name: true },
    });
  }

  updateRole(id, { role, employeeRoleId }) {
    return prisma.user.update({
      where: { id: BigInt(id) },
      data: { role, employeeRoleId },
      select: {
        id: true,
        userId: true,
        role: true,
        employeeRoleId: true,
      },
    });
  }

  updatePassword(id, passwordHash) {
    return prisma.user.update({
      where: { id: BigInt(id) },
      data: { passwordHash },
      select: {
        id: true,
        userId: true,
        role: true,
      },
    });
  }
}

module.exports = new UsersRepository();

const { prisma } = require('../../config/db');
const { httpError } = require('./http-error');
const { assertAccess } = require('./access.util');
const { isAdminLikeRole } = require('./role.util');

const WAREHOUSE_CODE = 'WH001';

/**
 * Resolve default warehouse location id (WH001). Cached per process.
 * @returns {Promise<bigint|null>}
 */
let _warehouseId = undefined;
async function getDefaultWarehouseId(tx = prisma) {
  if (_warehouseId !== undefined) return _warehouseId;
  const loc = await tx.location.findUnique({ where: { code: WAREHOUSE_CODE } });
  _warehouseId = loc ? loc.id : null;
  return _warehouseId;
}

/**
 * User's location_id, or null.
 * @returns {Promise<bigint|null>}
 */
async function getUserLocationId(userId, tx = prisma) {
  if (userId == null) return null;
  const user = await tx.user.findUnique({
    where: { id: BigInt(userId) },
    select: { locationId: true },
  });
  return user?.locationId ?? null;
}

/**
 * Resolve & authorize an optional billing location_id.
 * SA / ADMIN: validates existence (404), active (400), and scope via assertAccess (403).
 * SELLER / EMPLOYEE: ignores client-supplied location_id (returns null).
 * @param {{ id: number, role: string, locationId?: number|null, location?: object|null }} actor
 * @param {number|string|null|undefined} requestedLocationId
 * @returns {Promise<number|null>}
 */
async function resolveBillingLocationId(actor, requestedLocationId) {
  if (requestedLocationId == null || !isAdminLikeRole(actor?.role)) {
    return null;
  }
  const loc = await prisma.location.findUnique({
    where: { id: BigInt(requestedLocationId) },
    select: { id: true, warehouseId: true, isActive: true },
  });
  if (!loc) {
    throw httpError(404, 'Location not found');
  }
  if (!loc.isActive) {
    throw httpError(400, 'Location is inactive');
  }
  assertAccess(actor, {
    kind: 'location',
    locationId: Number(loc.id),
    warehouseId: loc.warehouseId != null ? Number(loc.warehouseId) : null,
  });
  return Number(loc.id);
}

module.exports = {
  WAREHOUSE_CODE,
  getDefaultWarehouseId,
  getUserLocationId,
  resolveBillingLocationId,
};

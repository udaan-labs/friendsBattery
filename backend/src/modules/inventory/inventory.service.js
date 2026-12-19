const crypto = require('crypto');
const inventoryRepository = require('./inventory.repository');
const { resolveUnitScope } = require('./inventory.scope');
const {
  getDefaultWarehouseId,
  getUserLocationId,
  resolveBillingLocationId,
} = require('../../shared/utils/location.util');
const { prisma } = require('../../config/db');
const { httpError } = require('../../shared/utils/http-error');
const { assertAccess } = require('../../shared/utils/access.util');
const { isAdminLikeRole } = require('../../shared/utils/role.util');
const {
  resolveAdminShopScope,
  isUserInShopScope,
  isLocationInShopScope,
} = require('../../shared/utils/shop-scope.util');
const ROLES = require('../../shared/constants/roles');
const shopsRepository = require('../shops/shops.repository');

/**
 * Inventory Service
 *
 * Contains all business logic for the inventory module.
 * Orchestrates transactions and interacts with the repository layer.
 * Does not access Express req/res directly.
 */
class InventoryService {
  _emptyInventoryPage(page, limit) {
    return {
      data: [],
      pagination: {
        total: 0,
        page: Number(page),
        limit: Number(limit),
        total_pages: 0
      }
    };
  }

  /**
   * Fetch inventory for a specific user.
   * Seller: owner_id = seller. Employee: current_location_id = employee.location_id.
   * SA/Admin may pass filterLocationId = units physically at that location.
   */
  async getInventory(userId, role, { search, page = 1, limit = 10, includeOutOfStock = false, locationId, filterLocationId, actor } = {}) {
    const skip = (page - 1) * limit;
    const includeOOS = String(includeOutOfStock) === 'true';

    let unitScope;
    if (filterLocationId != null && isAdminLikeRole(role)) {
      const location = await shopsRepository.findLocationById(filterLocationId);
      if (!location) {
        throw httpError(404, 'Location not found');
      }
      assertAccess(actor || { id: userId, role, locationId }, {
        kind: 'location',
        locationId: Number(location.id),
        warehouseId:
          location.warehouseId != null ? Number(location.warehouseId) : null,
      });
      unitScope = { currentLocationId: BigInt(location.id) };
    } else {
      unitScope = await resolveUnitScope(userId, role, locationId);
      if (!unitScope) {
        return this._emptyInventoryPage(page, limit);
      }
    }

    let products, total;
    [products, total] = await Promise.all([
      inventoryRepository.findInventory(unitScope, { search, skip, take: limit, includeOutOfStock: includeOOS }),
      inventoryRepository.countInventory(unitScope, { search, includeOutOfStock: includeOOS })
    ]);

    return {
      data: products.map(p => ({
        product_id: Number(p.id),
        product_name_id: Number(p.productNameId),
        product_model_id: Number(p.productModelId),
        brand: p.productName?.name || '',
        model: p.productModel?.name || '',
        quantity: p._count.units,
        min_price: Number(p.minPrice),
        offer_price: p.offerPrice ? Number(p.offerPrice) : null,
        min_unit_count_seller: Number(p.minUnitCountSeller),
        min_unit_count_admin: Number(p.minUnitCountAdmin),
        on_sale: p.onSale,
        is_low_stock: isAdminLikeRole(role)
          ? p._count.units <= Number(p.minUnitCountAdmin)
          : p._count.units <= Number(p.minUnitCountSeller)
      })),
      pagination: {
        total,
        page: Number(page),
        limit: Number(limit),
        total_pages: Math.ceil(total / limit)
      }
    };
  }

  /**
   * Fetch single inventory item details for a specific user.
   * Input: userId, productId
   * Output: Inventory item details
   */
  async getInventoryItem(userId, role, productId, locationId, actor) {
    const loc = (locationId != null && isAdminLikeRole(role))
      ? await shopsRepository.findLocationById(locationId)
      : null;
    if (loc) {
      assertAccess(actor || { id: userId, role, locationId }, {
        kind: 'location',
        locationId: Number(loc.id),
        warehouseId:
          loc.warehouseId != null ? Number(loc.warehouseId) : null,
      });
    }
    const unitScope = loc
      ? { currentLocationId: BigInt(loc.id) }
      : await resolveUnitScope(userId, role, locationId);
    if (!unitScope) {
      throw httpError(404, 'Inventory item not found');
    }

    const product = await inventoryRepository.findInventoryByProduct(unitScope, productId);
    
    if (!product) {
      throw httpError(404, 'Inventory item not found');
    }

    return {
      product_id: Number(product.id),
      product_name_id: Number(product.productNameId),
      product_model_id: Number(product.productModelId),
      brand: product.productName?.name || '',
      model: product.productModel?.name || '',
      quantity: product._count?.units ?? 0,
      min_price: Number(product.minPrice),
      offer_price: product.offerPrice ? Number(product.offerPrice) : null,
      min_unit_count_seller: Number(product.minUnitCountSeller),
      min_unit_count_admin: Number(product.minUnitCountAdmin),
      on_sale: product.onSale,
      is_low_stock: isAdminLikeRole(role)
        ? (product._count?.units ?? 0) <= Number(product.minUnitCountAdmin)
        : (product._count?.units ?? 0) <= Number(product.minUnitCountSeller),
      serial_numbers: product.units?.map(u => u.serialNumber) || []
    };
  }

  /**
   * Adjust stock levels (Admin only).
   * Body user_id names the owner target only — permission from actor (req.user).
   */
  async adjustInventory({ product_id, user_id, adjustment_quantity }, actor) {
    if (adjustment_quantity === 0) {
      return { success: true, message: 'No adjustment needed' };
    }

    // Hard cap — prevents accidental / abusive million-unit inserts
    if (Math.abs(Number(adjustment_quantity)) > 500) {
      throw httpError(400, 'Adjustment quantity cannot exceed 500 units per request');
    }

    const productIdBig = BigInt(product_id);
    const userIdBig = BigInt(user_id);

    // Never assign inventory ownership to EMPLOYEE / unknown roles
    const owner = await prisma.user.findUnique({
      where: { id: userIdBig },
      select: {
        id: true,
        role: true,
        parentId: true,
        locationId: true,
        location: { select: { warehouseId: true } },
      },
    });
    if (
      !owner ||
      (owner.role !== 'ADMIN' &&
        owner.role !== 'SUPER_ADMIN' &&
        owner.role !== 'SELLER')
    ) {
      throw httpError(400, 'Adjustment target must be an ADMIN, SUPER_ADMIN, or SELLER user');
    }

    // Body user_id = ownership target only; SA/Admin must still pass assertAccess
    assertAccess(actor, { kind: 'user', target: owner });

    const ownerType =
      owner.role === 'SUPER_ADMIN'
        ? 'SUPER_ADMIN'
        : owner.role === 'SELLER'
          ? 'SELLER'
          : 'ADMIN';

    // Wrap in a transaction to ensure atomicity
    return prisma.$transaction(async (tx) => {
      if (adjustment_quantity > 0) {
        const locationId =
          (await getUserLocationId(userIdBig, tx)) || (await getDefaultWarehouseId(tx));
        // Positive adjustment: increase stock by creating new product units
        const unitsData = Array.from({ length: adjustment_quantity }).map(() => ({
          productId: productIdBig,
          ownerId: userIdBig,
          ownerType,
          serialNumber: `ADJ-${Date.now()}-${crypto.randomUUID()}`,
          status: 'AVAILABLE',
          ...(locationId ? { currentLocationId: locationId } : {}),
        }));

        const createdUnits = await inventoryRepository.createInventory(unitsData, tx);
        const auditLogs = createdUnits.map(unit => ({
          productUnitId: unit.id,
          toUserId: userIdBig,
          action: 'ADJUSTED',
          ...(locationId ? { toLocationId: locationId } : {}),
        }));
        await inventoryRepository.createInventoryTransaction(auditLogs, tx);
      } else {
        // Negative adjustment: decrease stock (atomic claim AVAILABLE→DEFECTIVE)
        // Qty path claims by ownerId=user_id (aligns with list when UI passes that owner).
        // Serial-based scrap is removeUnit; adjust has no serials (Flutter C4).
        const decreaseAmount = Math.abs(adjustment_quantity);
        const availableUnits = await inventoryRepository.findAvailableUnits(userIdBig, productIdBig, decreaseAmount, tx);

        if (availableUnits.length < decreaseAmount) {
          throw httpError(400, 'Not enough stock to decrease');
        }

        const unitIds = availableUnits.map(u => u.id);
        const claimed = await inventoryRepository.claimUnits(
          unitIds,
          { status: 'AVAILABLE', ownerId: userIdBig },
          { status: 'DEFECTIVE' },
          tx
        );
        if (claimed.count !== unitIds.length) {
          throw httpError(409, 'Stock changed during adjustment. Retry.');
        }

        const auditLogs = unitIds.map(unitId => ({
          productUnitId: unitId,
          toUserId: userIdBig,
          action: 'ADJUSTED',
        }));
        await inventoryRepository.createInventoryTransaction(auditLogs, tx);
      }
      
      return { adjusted: true, adjustment_quantity };
    });
  }


  /**
   * Update stock (Admin / Super Admin).
   * SA: optional location_id (any active location / warehouse).
   * Shop Admin: always own users.location_id (client location_id ignored).
   *
   * @param {number} adminId
   * @param {object} payload
   * @param {{ role?: string, locationId?: number|null }} [actor]
   */
  async updateStock(adminId, { productNameId, productModelId, quantity, serial_numbers, minSellPrice, minUnitCountAdmin, minUnitCountSeller, onSale, location_id }, actor = {}) {
    const role = actor.role;
    const actorLocationId = actor.locationId != null ? Number(actor.locationId) : null;

    // 1. Validate product name existence
    const productName = await prisma.productName.findUnique({
      where: { id: BigInt(productNameId) }
    });
    if (!productName) {
      throw httpError(404, 'Product name not found');
    }

    // 2. Validate product model existence and that it belongs to the product name
    const productModel = await prisma.productModel.findUnique({
      where: { id: BigInt(productModelId) }
    });
    if (!productModel || Number(productModel.productNameId) !== productNameId) {
      throw httpError(404, 'Product model not found or does not belong to the selected product name');
    }

    // Resolve target location (req.user.locationId is DB-fresh each request)
    let resolvedLocationId = null;
    if (role === 'ADMIN') {
      if (actorLocationId == null) {
        throw httpError(400, 'Your account has no shop location. Contact Super Admin before adding stock.');
      }
      const loc = await prisma.location.findFirst({
        where: { id: BigInt(actorLocationId), isActive: true },
        select: { id: true },
      });
      if (!loc) {
        throw httpError(400, 'Shop location not found or inactive');
      }
      resolvedLocationId = loc.id;
    } else if (location_id != null) {
      const loc = await prisma.location.findFirst({
        where: { id: BigInt(location_id), isActive: true },
        select: { id: true },
      });
      if (!loc) {
        throw httpError(400, 'Location not found or inactive');
      }
      resolvedLocationId = loc.id;
    }

    const serials = Array.isArray(serial_numbers)
      ? serial_numbers.map((s) => String(s).trim()).filter(Boolean)
      : [];
    const addCount = serials.length > 0 ? serials.length : (quantity || 0);

    return prisma.$transaction(async (tx) => {
      // Find or create product
      let product = await tx.product.findFirst({
        where: {
          productNameId: BigInt(productNameId),
          productModelId: BigInt(productModelId)
        }
      });

      if (!product) {
        product = await tx.product.create({
          data: {
            productNameId: BigInt(productNameId),
            productModelId: BigInt(productModelId),
            minPrice: minSellPrice !== undefined ? minSellPrice : 0,
            onSale: onSale !== undefined ? onSale : false,
            stockQuantity: 0,
            minUnitCountAdmin: minUnitCountAdmin !== undefined ? minUnitCountAdmin : 0,
            minUnitCountSeller: minUnitCountSeller !== undefined ? minUnitCountSeller : 0
          }
        });
      } else if (
        minSellPrice !== undefined ||
        onSale !== undefined ||
        minUnitCountAdmin !== undefined ||
        minUnitCountSeller !== undefined
      ) {
        product = await tx.product.update({
          where: { id: product.id },
          data: {
            ...(minSellPrice !== undefined ? { minPrice: minSellPrice } : {}),
            ...(onSale !== undefined ? { onSale } : {}),
            ...(minUnitCountAdmin !== undefined ? { minUnitCountAdmin } : {}),
            ...(minUnitCountSeller !== undefined ? { minUnitCountSeller } : {})
          }
        });
      }

      let placedLocationId = resolvedLocationId;
      const ownerType = role === 'SUPER_ADMIN' ? 'SUPER_ADMIN' : 'ADMIN';
      if (addCount > 0) {
        if (!placedLocationId) {
          placedLocationId =
            (await getUserLocationId(adminId, tx)) || (await getDefaultWarehouseId(tx));
        }
        const loc = placedLocationId ? { currentLocationId: placedLocationId } : {};
        if (serials.length) {
          const taken = await tx.productUnit.findFirst({
            where: { serialNumber: { in: serials } },
            select: { serialNumber: true },
          });
          if (taken) {
            throw httpError(400, `Serial number already exists: ${taken.serialNumber}`);
          }
        }
        const unitsData = serials.length
          ? serials.map((serialNumber) => ({
              productId: product.id,
              ownerId: adminId,
              ownerType,
              serialNumber,
              status: 'AVAILABLE',
              ...loc,
            }))
          : Array.from({ length: addCount }).map(() => ({
              productId: product.id,
              ownerId: adminId,
              ownerType,
              serialNumber: `STK-${Date.now()}-${crypto.randomUUID()}`,
              status: 'AVAILABLE',
              ...loc,
            }));
        let createdUnits;
        try {
          createdUnits = await inventoryRepository.createInventory(unitsData, tx);
        } catch (err) {
          if (err.code === 'P2002') {
            throw httpError(400, 'Serial number already exists');
          }
          throw err;
        }
        await inventoryRepository.createInventoryTransaction(
          createdUnits.map((unit) => ({
            productUnitId: unit.id,
            toUserId: BigInt(adminId),
            action: 'RECEIVED',
            ...(placedLocationId ? { toLocationId: placedLocationId } : {}),
          })),
          tx
        );
      }

      const availableCount = await tx.productUnit.count({
        where: {
          productId: product.id,
          ownerId: BigInt(adminId),
          status: 'AVAILABLE',
          ...(placedLocationId ? { currentLocationId: placedLocationId } : {}),
        },
      });

      return {
        productNameId,
        productModelId,
        quantity: availableCount,
        minSellPrice: Number(product.minPrice),
        minUnitCountAdmin: Number(product.minUnitCountAdmin),
        minUnitCountSeller: Number(product.minUnitCountSeller),
        onSale: product.onSale,
        location_id: placedLocationId != null ? Number(placedLocationId) : null,
      };
    });
  }

  /**
   * Fetch details of a product (stock count & min sell price) by product name and model IDs
   */
  async getProductDetails(userId, role, { productNameId, productModelId, locationId }) {
    // 1. Find product
    const product = await prisma.product.findFirst({
      where: {
        productNameId: BigInt(productNameId),
        productModelId: BigInt(productModelId)
      }
    });

    if (!product) {
      return {
        productId: null,
        currentStock: 0,
        minSellPrice: 0
      };
    }

    const unitScope = await resolveUnitScope(userId, role, locationId);
    const stockCount = unitScope
      ? await prisma.productUnit.count({
          where: {
            productId: product.id,
            ...unitScope,
            status: 'AVAILABLE'
          }
        })
      : 0;

    return {
      productId: Number(product.id),
      currentStock: stockCount,
      minSellPrice: Number(product.minPrice)
    };
  }

  /**
   * Fetch available serial numbers for a product in the user's inventory scope.
   */
  async getAvailableSerials(userId, role, { productNameId, productModelId, locationId }) {
    const unitScope = await resolveUnitScope(userId, role, locationId);
    if (!unitScope) {
      return [];
    }
    return inventoryRepository.findAvailableSerials(unitScope, { productNameId, productModelId });
  }

  /**
   * Fetch inventory details grouped by ProductName -> Product.
   * Seller: by owner. Employee: by current_location_id.
   */
  async getInventoryDetails(userId, role, { product_name_id, search, page = 1, limit = 10, locationId } = {}) {
    const pageNum = Number(page);
    const limitNum = Number(limit);
    const skip = (pageNum - 1) * limitNum;

    const unitScope = await resolveUnitScope(userId, role, locationId);
    if (!unitScope) {
      return {
        // Shape matches Swagger / OpenAPI (categories hierarchy) used by admin View Stock.
        categories: [],
        pagination: {
          total: 0,
          page: Number(page),
          limit: Number(limit),
          totalPages: 0
        }
      };
    }

    const filters = {
      productNameId: product_name_id,
      search,
      skip,
      take: limitNum
    };

    // 1. Fetch paginated products and total product count
    const [products, total] = await Promise.all([
      inventoryRepository.findInventoryDetails(filters),
      inventoryRepository.countInventoryDetails(filters)
    ]);

    if (products.length === 0) {
      return {
        categories: [],
        pagination: {
          total,
          page: Number(page),
          limit: Number(limit),
          totalPages: Math.ceil(total / limitNum) || 0
        }
      };
    }

    // 2. Extract unique product and product name IDs in the current page
    const productIds = products.map(p => p.id);
    const productNameIds = [...new Set(products.map(p => p.productNameId))];

    // 3. Fetch product unit aggregates (total, sold, remaining)
    const unitGroups = await inventoryRepository.aggregateUnitCounts(productIds, unitScope);
    const countMap = {};
    for (const group of unitGroups) {
      const pid = Number(group.productId);
      const status = group.status;
      const count = group._count.id;

      if (!countMap[pid]) {
        countMap[pid] = { total: 0, sold: 0, remaining: 0 };
      }

      countMap[pid].total += count;

      if (status === 'SOLD') {
        countMap[pid].sold += count;
      } else if (status === 'AVAILABLE') {
        countMap[pid].remaining += count;
      }
    }

    // 4. Fetch ProductName Stats (Total products and total available inventory)
    const productNameStats = await Promise.all(
      productNameIds.map(async (nameId) => {
        const stats = await inventoryRepository.getProductNameStats(nameId, unitScope);
        return { productNameId: nameId, ...stats };
      })
    );

    const productNameMap = new Map(productNameStats.map(s => [s.productNameId, s]));

    // 5. Build hierarchy: ProductName -> Product (internal)
    const productNames = [];
    for (const product of products) {
      const nameId = product.productNameId;
      const prodId = product.id;

      // Find or create ProductName node
      let nameNode = productNames.find(n => n.productNameId === Number(nameId));
      if (!nameNode) {
        const nameStats = productNameMap.get(nameId) || { totalProducts: 0, totalInventory: 0 };
        nameNode = {
          productNameId: Number(nameId),
          productNameLabel: product.productName.name,
          totalProducts: nameStats.totalProducts,
          totalInventory: nameStats.totalInventory,
          products: []
        };
        productNames.push(nameNode);
      }

      // Add Product node
      const counts = countMap[Number(prodId)] || { total: 0, sold: 0, remaining: 0 };
      nameNode.products.push({
        productId: Number(prodId),
        productModel: product.productModel.name,
        totalQuantity: counts.total,
        soldQuantity: counts.sold,
        remainingQuantity: counts.remaining
      });
    }

    // Map to OpenAPI "categories → subcategories → products" for Flutter admin View Stock.
    const categories = productNames.map((nameNode) => ({
      categoryId: String(nameNode.productNameId),
      categoryName: nameNode.productNameLabel,
      subcategories: [
        {
          subcategoryName: 'Models',
          products: nameNode.products.map((p) => ({
            productName: p.productModel,
            totalQuantity: p.totalQuantity,
            soldQuantity: p.soldQuantity,
            remainingQuantity: p.remainingQuantity
          }))
        }
      ]
    }));

    return {
      categories,
      pagination: {
        total,
        page: Number(page),
        limit: Number(limit),
        totalPages: Math.ceil(total / limitNum) || 0
      }
    };
  }

  /**
   * Scan serial for sale.
   * Admin/Seller: unit owned by actor. Employee: AVAILABLE at actor's shop location.
   * @param {string} serialNumber
   * @param {{ id: number, role: string, locationId?: number|null }} actor
   */
  async scanForSale(serialNumber, actor, requestedLocationId = null) {
    const cleanSerial = serialNumber ? serialNumber.trim() : '';
    const where = {
      serialNumber: { equals: cleanSerial, mode: 'insensitive' },
      status: 'AVAILABLE',
    };

    if (actor.role === ROLES.EMPLOYEE) {
      if (actor.locationId == null) {
        throw httpError(400, 'Your account has no shop location. Contact admin.');
      }
      where.currentLocationId = BigInt(actor.locationId);
    } else {
      const targetLocationId = await resolveBillingLocationId(
        actor,
        requestedLocationId
      );
      if (targetLocationId != null) {
        where.currentLocationId = BigInt(targetLocationId);
      } else {
        where.ownerId = BigInt(actor.id);
      }
    }

    const unit = await prisma.productUnit.findFirst({
      where,
      include: {
        product: {
          include: {
            productName: true,
            productModel: true,
          },
        },
      },
    });

    if (!unit) {
      throw httpError(
        404,
        requestedLocationId != null && isAdminLikeRole(actor.role)
          ? 'Product not found in the selected shop inventory'
          : 'Product not found in your available inventory'
      );
    }

    return {
      productId: Number(unit.productId),
      productNameId: Number(unit.product.productNameId),
      productModelId: Number(unit.product.productModelId),
      productName: unit.product.productName.name,
      productModel: unit.product.productModel.name,
      minSellPrice: Number(unit.product.minPrice),
    };
  }

  /**
   * Remove a specific serial number unit from inventory (Admin / Super Admin only).
   */
  async removeUnit(serialNumber, actor) {
    if (!isAdminLikeRole(actor.role)) {
      throw httpError(403, 'Only Admins can remove inventory units');
    }

    const cleanSerial = serialNumber ? serialNumber.trim() : '';
    const unit = await inventoryRepository.findUnitBySerial(cleanSerial);

    if (!unit || unit.status !== 'AVAILABLE') {
      throw httpError(404, 'Available inventory unit not found for this serial number');
    }

    let inShop = false;
    if (actor.role === ROLES.ADMIN) {
      const scope = resolveAdminShopScope(actor);
      const owner = await prisma.user.findUnique({
        where: { id: unit.ownerId },
        select: {
          id: true,
          parentId: true,
          locationId: true,
          location: { select: { warehouseId: true } },
        },
      });
      inShop = !!(owner && isUserInShopScope(owner, scope));
      if (!inShop && unit.currentLocationId != null) {
        const loc = await shopsRepository.findLocationById(unit.currentLocationId);
        inShop = !!(loc && isLocationInShopScope(loc, scope));
      }
    }
    assertAccess(actor, { kind: 'owned', ownerId: unit.ownerId, inShop });

    await inventoryRepository.removeUnit(unit.id, BigInt(actor.id));
    return { success: true, message: `Serial number ${cleanSerial} removed from inventory` };
  }
}

module.exports = new InventoryService();

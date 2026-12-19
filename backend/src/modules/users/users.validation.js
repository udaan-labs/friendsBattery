const { z } = require('zod');

const listAccountsSchema = z.object({
  query: z.object({
    role: z.enum(['ADMIN', 'SELLER', 'EMPLOYEE']),
  }),
});

const setActiveSchema = z.object({
  params: z.object({
    id: z.string().regex(/^\d+$/).transform(Number),
  }),
  body: z.object({
    is_active: z.boolean(),
  }),
});

const changePasswordSchema = z.object({
  params: z.object({
    id: z.string().regex(/^\d+$/).transform(Number),
  }),
  body: z.object({
    password: z.string().min(6, 'Password must be at least 6 characters long'),
  }),
});

const changeRoleSchema = z.object({
  params: z.object({
    id: z.string().regex(/^\d+$/).transform(Number),
  }),
  body: z.object({
    role: z.enum(['ADMIN', 'SELLER', 'EMPLOYEE']),
    employee_role_id: z.number().int().positive().optional().nullable(),
  }),
});

module.exports = {
  listAccountsSchema,
  setActiveSchema,
  changePasswordSchema,
  changeRoleSchema,
};

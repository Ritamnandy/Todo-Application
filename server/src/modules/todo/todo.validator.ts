import { z } from "zod";

const taskStatusSchema = z.enum( [ "pending", "in_progress", "completed", "cancelled" ] );
const taskPrioritySchema = z.enum( [ "low", "medium", "high" ] );

const dueAtSchema = z.iso.datetime().transform( ( value ) => new Date( value ) );

const createTodoSchema = z.object( {
    title: z.string().trim().min( 1 ).max( 255 ),
    description: z.string().trim().max( 10_000 ).nullable().optional(),
    priority: taskPrioritySchema.optional(),
    status: taskStatusSchema.optional(),
    dueAt: dueAtSchema.nullable().optional(),
} ).strict();

const updateTodoSchema = createTodoSchema.partial().strict().refine(
    ( value ) => Object.keys( value ).length > 0,
    { message: "Provide at least one field to update" }
);

const filterTodosSchema = z.object( {
    status: taskStatusSchema.optional(),
    priority: taskPrioritySchema.optional(),
    q: z.string().trim().max( 200 ).optional(),
    dueBefore: dueAtSchema.optional(),
    dueAfter: dueAtSchema.optional(),
    page: z.coerce.number().int().min( 1 ).default( 1 ),
    pageSize: z.coerce.number().int().min( 1 ).max( 100 ).default( 20 ),
    sortBy: z.enum( [ "createdAt", "updatedAt", "dueAt", "title" ] ).default( "createdAt" ),
    sortOrder: z.enum( [ "asc", "desc" ] ).default( "desc" ),
} ).strict().refine(
    ( value ) => !value.dueBefore || !value.dueAfter || value.dueAfter <= value.dueBefore,
    { message: "dueAfter must be before or equal to dueBefore", path: [ "dueAfter" ] }
);

const todoIdParamsSchema = z.object( {
    todoId: z.string().trim().min( 1 ).max( 64 ),
} ).strict();

export const todoSchemas = {
    create: createTodoSchema,
    update: updateTodoSchema,
    filter: filterTodosSchema,
    todoIdParams: todoIdParamsSchema,
};

export type CreateTodoInput = z.infer<typeof createTodoSchema>;
export type UpdateTodoInput = z.infer<typeof updateTodoSchema>;
export type FilterTodosInput = z.infer<typeof filterTodosSchema>;

import { PrismaClientKnownRequestError, PrismaClientValidationError } from "@prisma/client/runtime/client";
import type { Prisma } from "../../generated/prisma/client.js";
import { prisma } from "../configs/prisma.js";
import type { ITodoRepository, TodoListResult } from "../shared/interface/todo.repository.types.js";
import type { CreateTodoInput, FilterTodosInput, UpdateTodoInput } from "../modules/todo/todo.validator.js";
import { ApiError } from "../shared/utils/apiError.js";
import { logger } from "../shared/utils/logger.js";

class TodoRepository implements ITodoRepository
{
    private handleError ( error: unknown, context: string ): never
    {
        if ( error instanceof PrismaClientKnownRequestError )
        {
            if ( error.code === "P2025" ) throw ApiError.notFound( "Todo not found" );
            logger.error( { context, code: error.code, error: error.message }, "Todo database operation failed" );
        } else if ( error instanceof PrismaClientValidationError )
        {
            logger.warn( { context, error: error.message }, "Invalid todo database input" );
            throw ApiError.badRequest( "Invalid todo data" );
        } else
        {
            logger.error( { context, error }, "Todo database operation failed" );
        }

        throw ApiError.internalServerError( "Todo operation failed. Please try again later." );
    }

    async create ( userId: string, input: CreateTodoInput )
    {
        try
        {
            const data: Prisma.TaskUncheckedCreateInput = { userId, title: input.title };
            if ( input.description !== undefined ) data.description = input.description;
            if ( input.priority !== undefined )
            { 
                data.priority = input.priority
            } else
            { 
                data.priority = "low"
            };
            if ( input.status !== undefined )
            { 
                data.status = input.status 
            } else
            { 
                data.status = "pending"
            };
            if ( input.dueAt !== undefined )
            {
                data.dueAt = input.dueAt
            } else
            {
                data.dueAt = null
            }
            return await prisma.task.create( { data } );
        } catch ( error )
        {
            this.handleError( error, "create" );
        }
    }

    async getAll ( userId: string )
    {
        try
        {
            return await prisma.task.findMany( {
                where: { userId },
                orderBy: [ { createdAt: "desc" }, { id: "asc" } ],
            } );
        } catch ( error )
        {
            this.handleError( error, "get all" );
        }
    }

    async update ( userId: string, todoId: string, input: UpdateTodoInput )
    {
        try
        {
            const data: Prisma.TaskUpdateManyMutationInput = {};
            if ( input.title !== undefined ) data.title = input.title;
            if ( input.description !== undefined ) data.description = input.description;
            if ( input.priority !== undefined ) data.priority = input.priority;
            if ( input.status !== undefined ) data.status = input.status;
            if ( input.dueAt !== undefined ) data.dueAt = input.dueAt;
            const updated = await prisma.task.updateMany( {
                where: { id: todoId, userId },
                data,
            } );
            if ( updated.count === 0 ) return null;

            return await prisma.task.findFirst( { where: { id: todoId, userId } } );
        } catch ( error )
        {
            this.handleError( error, "update" );
        }
    }

    async delete ( userId: string, todoId: string )
    {
        try
        {
            const deleted = await prisma.task.deleteMany( { where: { id: todoId, userId } } );
            return deleted.count > 0;
        } catch ( error )
        {
            this.handleError( error, "delete" );
        }
    }

    async filter ( userId: string, input: FilterTodosInput ): Promise<TodoListResult>
    {
        try
        {
            const where: Prisma.TaskWhereInput = {
                userId,
                ...( input.status && { status: input.status } ),
                ...( input.priority && { priority: input.priority } ),
                ...( input.q && {
                    OR: [
                        { title: { contains: input.q, mode: "insensitive" } },
                        { description: { contains: input.q, mode: "insensitive" } },
                    ],
                } ),
                ...( ( input.dueAfter || input.dueBefore ) && {
                    dueAt: {
                        ...( input.dueAfter && { gte: input.dueAfter } ),
                        ...( input.dueBefore && { lte: input.dueBefore } ),
                    },
                } ),
            };
            const orderBy: Prisma.TaskOrderByWithRelationInput[] = [
                { [ input.sortBy ]: input.sortOrder },
                { id: "asc" },
            ];
            const skip = ( input.page - 1 ) * input.pageSize;

            const [ items, total ] = await Promise.all( [
                prisma.task.findMany( { where, orderBy, skip, take: input.pageSize } ),
                prisma.task.count( { where } ),
            ] );
            return { items, total };
        } catch ( error )
        {
            this.handleError( error, "filter" );
        }
    }
}

export const todoRepository = new TodoRepository();

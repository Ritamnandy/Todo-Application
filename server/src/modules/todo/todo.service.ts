import type { ITodoRepository } from "../../shared/interface/todo.repository.types.js";
import { ApiError } from "../../shared/utils/apiError.js";
import { todoRepository } from "../../repository/todo.repository.js";
import type { CreateTodoInput, FilterTodosInput, UpdateTodoInput } from "./todo.validator.js";
import type { ICacheRepository } from "../../shared/interface/redis.repository.types.js";
import { cacheRepository } from "../../repository/redis.repositoy.js";
import { logger } from "../../shared/utils/logger.js";

export class TodoService
{
    constructor ( private readonly repository: ITodoRepository, private readonly redisService: ICacheRepository ) { }
    private todoGetAllKey ( userId: string )
    {
        return `todos:get-all:${ userId }`;
    }
    private todoFilterKey ( userId: string, input: FilterTodosInput )
    {
        return `todos:filter:${ userId }:${ JSON.stringify( input ) }`;
    }
    async create ( userId: string, input: CreateTodoInput )
    {

        const response = await this.repository.create( userId, input );
        if ( response )
        {
            await this.redisService.delete( this.todoGetAllKey( userId ) );
        }
        return response;
    }

    async getAll ( userId: string )
    {

        const cacheResponse = await this.redisService.get( this.todoGetAllKey( userId ) )
        if ( cacheResponse )
        {
            return JSON.parse( cacheResponse )
        } else
        {
            const response = await this.repository.getAll( userId )
            this.redisService.set( this.todoGetAllKey( userId ), JSON.stringify( response ), 60 * 5 )
            return response
        }
    }

    async update ( userId: string, todoId: string, input: UpdateTodoInput )
    {
        const todo = await this.repository.update( userId, todoId, input );
        if ( !todo ) throw ApiError.notFound( "Todo not found" );
        await this.redisService.delete( this.todoGetAllKey( userId ) );
        return todo;
    }

    async delete ( userId: string, todoId: string )
    {
        const deleted = await this.repository.delete( userId, todoId );
        if ( !deleted ) throw ApiError.notFound( "Todo not found" );
        await this.redisService.delete( this.todoGetAllKey( userId ) );
        return { message: "Todo deleted successfully" };
    }

    async filter ( userId: string, input: FilterTodosInput )
    {
        const cacheKey = this.todoFilterKey( userId, input );

        // 1. Check Redis cache
        try
        {
            const cachedData = await this.redisService.get( cacheKey );

            if ( cachedData )
            {
                return JSON.parse( cachedData );
            }
        } catch ( error )
        {
            logger.error( { error }, "Redis cache read failed" );
        }

        // 2. Fetch from database
        const { items, total } = await this.repository.filter(
            userId,
            input
        );

        const result = {
            items,
            pagination: {
                page: input.page,
                pageSize: input.pageSize,
                total,
                totalPages: Math.ceil( total / input.pageSize ),
            },
        };

        // 3. Save in Redis
        try
        {
            await this.redisService.set(
                cacheKey,
                JSON.stringify( result ),
                60
            );
        } catch ( error )
        {
            logger.error( { error }, "Redis cache write failed" );
        }

        return result;
    }
}

export const todoService = new TodoService( todoRepository, cacheRepository );

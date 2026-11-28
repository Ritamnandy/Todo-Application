import type { ITodoRepository } from "../../shared/interface/todo.repository.types.js";
import { ApiError } from "../../shared/utils/apiError.js";
import { todoRepository } from "../../repository/todo.repository.js";
import type { CreateTodoInput, FilterTodosInput, UpdateTodoInput } from "./todo.validator.js";

export class TodoService
{
    constructor ( private readonly repository: ITodoRepository ) { }

    create ( userId: string, input: CreateTodoInput )
    {
        return this.repository.create( userId, input );
    }

    async update ( userId: string, todoId: string, input: UpdateTodoInput )
    {
        const todo = await this.repository.update( userId, todoId, input );
        if ( !todo ) throw ApiError.notFound( "Todo not found" );
        return todo;
    }

    async delete ( userId: string, todoId: string )
    {
        const deleted = await this.repository.delete( userId, todoId );
        if ( !deleted ) throw ApiError.notFound( "Todo not found" );
        return { message: "Todo deleted successfully" };
    }

    async filter ( userId: string, input: FilterTodosInput )
    {
        const { items, total } = await this.repository.filter( userId, input );
        return {
            items,
            pagination: {
                page: input.page,
                pageSize: input.pageSize,
                total,
                totalPages: Math.ceil( total / input.pageSize ),
            },
        };
    }
}

export const todoService = new TodoService( todoRepository );

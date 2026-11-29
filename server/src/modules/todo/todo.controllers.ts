import type { Request, Response } from "express";
import { todoService } from "./todo.instance.js";
import { asyncHandler } from "../../shared/utils/asyncHandler.js";
import { ApiError } from "../../shared/utils/apiError.js";
import { ApiResponse } from "../../shared/utils/apiResponse.js";
import type { FilterTodosInput } from "./todo.validator.js";

const getUserId = ( req: Request ): string =>
{
    const userId = req.user?.id;
    if ( typeof userId !== "string" || userId.length === 0 )
    {
        throw ApiError.unauthorized( "Unauthorized request" );
    }
    return userId;
};

const getTodoId = ( req: Request ): string =>
{
    const todoId = req.params.todoId;
    if ( typeof todoId !== "string" ) throw ApiError.badRequest( "Invalid todo ID" );
    return todoId;
};

const createTodoController = asyncHandler( async ( req: Request, res: Response ) =>
{
    const todo = await todoService.create( getUserId( req ), req.body );
    return res.status( 201 ).json( ApiResponse.created( "Todo created successfully", todo ) );
} );

const getAllTodosController = asyncHandler( async ( req: Request, res: Response ) =>
{
    const todos = await todoService.getAll( getUserId( req ) );
    return res.status( 200 ).json( ApiResponse.ok( "Todos retrieved successfully", todos ) );
} );

const updateTodoController = asyncHandler( async ( req: Request, res: Response ) =>
{
    const todo = await todoService.update( getUserId( req ), getTodoId( req ), req.body );
    return res.status( 200 ).json( ApiResponse.ok( "Todo updated successfully", todo ) );
} );

const deleteTodoController = asyncHandler( async ( req: Request, res: Response ) =>
{
    const result = await todoService.delete( getUserId( req ), getTodoId( req ) );
    return res.status( 200 ).json( ApiResponse.ok( result.message, null ) );
} );

const filterTodosController = asyncHandler( async ( req: Request, res: Response ) =>
{
    const result = await todoService.filter( getUserId( req ), res.locals.validatedQuery as FilterTodosInput );
    return res.status( 200 ).json( ApiResponse.paginated(
        result.items,
        result.pagination.page,
        result.pagination.pageSize,
        result.pagination.total,
        "Todos retrieved successfully"
    ) );
} );

export { createTodoController, getAllTodosController, updateTodoController, deleteTodoController, filterTodosController };

import { tool } from "@langchain/core/tools";
import { z } from "zod";
import { todoService } from "../../todo/todo.instance.js";

const statusSchema = z.enum( [ "pending", "in_progress", "completed", "cancelled" ] );
const prioritySchema = z.enum( [ "low", "medium", "high" ] );
const dateSchema = z.iso.datetime( { offset: true } ).transform( ( value ) => new Date( value ) );

const toToolTodo = ( todo: {
    id: string;
    title: string;
    description: string | null;
    priority: string;
    status: string;
    dueAt: Date | null;
    createdAt: Date;
    updatedAt: Date;
} ) => ( {
    id: todo.id,
    title: todo.title,
    description: todo.description,
    priority: todo.priority,
    status: todo.status,
    dueAt: todo.dueAt,
    createdAt: todo.createdAt,
    updatedAt: todo.updatedAt,
} );

type ToolTodo = Parameters<typeof toToolTodo>[0];

export function createTodoTools ( userId: string )
{
    const createTodo = tool(
        async ( { title, description, priority, dueAt } ) =>
        {
            const todo = await todoService.create( userId, {
                title,
                ...( description !== undefined && { description } ),
                priority,
                ...( dueAt !== undefined && { dueAt } ),
            } );
            return JSON.stringify( { success: true, todo: toToolTodo( todo ) } );
        },
        {
            name: "create_todo",
            description: "Create a todo only when the user explicitly asks. Do not infer missing details that change the task.",
            schema: z.object( {
                title: z.string().trim().min( 1 ).max( 255 ),
                description: z.string().trim().max( 10_000 ).nullable().optional(),
                priority: prioritySchema.default( "medium" ),
                dueAt: dateSchema.nullable().optional(),
            } ).strict(),
        }
    );

    const getTodos = tool(
        async ( { status, priority, query } ) =>
        {
            const todos: ToolTodo[] = await todoService.getAll( userId );
            const normalizedQuery = query?.toLocaleLowerCase();
            const matchingTodos = todos.filter( ( todo ) =>
                ( !status || todo.status === status ) &&
                ( !priority || todo.priority === priority ) &&
                ( !normalizedQuery ||
                    todo.title.toLocaleLowerCase().includes( normalizedQuery ) ||
                    ( todo.description ?? "" ).toLocaleLowerCase().includes( normalizedQuery ) )
            );
            const pageSize = 25;
            return JSON.stringify( {
                success: true,
                items: matchingTodos.slice( 0, pageSize ).map( toToolTodo ),
                pagination: {
                    page: 1,
                    pageSize,
                    total: matchingTodos.length,
                    totalPages: Math.ceil( matchingTodos.length / pageSize ),
                },
            } );
        },
        {
            name: "get_todos",
            description: "List the authenticated user's todos. Results are limited to the most recent 25 todos.",
            schema: z.object( {
                status: statusSchema.optional(),
                priority: prioritySchema.optional(),
                query: z.string().trim().max( 200 ).optional(),
            } ).strict(),
        }
    );

    const updateTodo = tool(
        async ( { todoId, title, description, status, priority, dueAt } ) =>
        {
            const todo = await todoService.update( userId, todoId, {
                ...( title !== undefined && { title } ),
                ...( description !== undefined && { description } ),
                ...( status !== undefined && { status } ),
                ...( priority !== undefined && { priority } ),
                ...( dueAt !== undefined && { dueAt } ),
            } );
            return JSON.stringify( { success: true, todo: toToolTodo( todo ) } );
        },
        {
            name: "update_todo",
            description: "Update one of the authenticated user's todos only when the user explicitly asks. Use the todo ID returned by get_todos; never guess an ID.",
            schema: z.object( {
                todoId: z.string().trim().min( 1 ).max( 64 ),
                title: z.string().trim().min( 1 ).max( 255 ).optional(),
                description: z.string().trim().max( 10_000 ).nullable().optional(),
                status: statusSchema.optional(),
                priority: prioritySchema.optional(),
                dueAt: dateSchema.nullable().optional(),
            } ).strict().refine( ( value ) => Object.keys( value ).length > 1, {
                message: "Provide at least one todo field to update",
            } ),
        }
    );

    const deleteTodo = tool(
        async ( { todoId } ) =>
        {
            const result = await todoService.delete( userId, todoId );
            return JSON.stringify( {
                success: true,
                todoId,
                message: result.message,
            } );
        },
        {
            name: "delete_todo",
            description: "Permanently delete one of the authenticated user's todos only after an explicit delete request. First identify the exact todo using get_todos; never guess an ID or delete multiple todos.",
            schema: z.object( {
                todoId: z.string().trim().min( 1 ).max( 64 ),
            } ).strict(),
        }
    );

    return [ createTodo, getTodos, updateTodo, deleteTodo ];
}

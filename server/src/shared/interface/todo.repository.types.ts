import type { TaskModel } from "../../../generated/prisma/models.js";
import type { CreateTodoInput, FilterTodosInput, UpdateTodoInput } from "../../modules/todo/todo.validator.js";

export type TodoListResult = {
    items: TaskModel[];
    total: number;
};

export interface ITodoRepository
{
    create: ( userId: string, input: CreateTodoInput ) => Promise<TaskModel>;
    getAll: ( userId: string ) => Promise<TaskModel[]>;
    update: ( userId: string, todoId: string, input: UpdateTodoInput ) => Promise<TaskModel | null>;
    delete: ( userId: string, todoId: string ) => Promise<boolean>;
    filter: ( userId: string, input: FilterTodosInput ) => Promise<TodoListResult>;
}

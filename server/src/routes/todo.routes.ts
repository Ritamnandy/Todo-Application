import { Router } from "express";
import { createTodoController, deleteTodoController, filterTodosController, updateTodoController } from "../modules/todo/todo.controllers.js";
import { todoSchemas } from "../modules/todo/todo.validator.js";
import { verifyJwt } from "../shared/middlewares/auth.middlewares.js";
import { userLimiter } from "../shared/middlewares/rate_limit.widdlewares.js";
import { validate } from "../shared/middlewares/validate.middlewares.js";

const todoRouter = Router();

todoRouter.use( verifyJwt, userLimiter );

todoRouter.get( "/", validate( todoSchemas.filter, "query" ), filterTodosController );
todoRouter.post( "/", validate( todoSchemas.create ), createTodoController );
todoRouter.patch( "/:todoId", validate( todoSchemas.todoIdParams, "params" ), validate( todoSchemas.update ), updateTodoController );
todoRouter.delete( "/:todoId", validate( todoSchemas.todoIdParams, "params" ), deleteTodoController );

export { todoRouter };

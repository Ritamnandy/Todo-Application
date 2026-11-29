import { cacheRepository } from "../../repository/redis.repositoy.js";
import { todoRepository } from "../../repository/todo.repository.js";
import { TodoService } from "./todo.service.js";

/** Production service wiring. Keep this out of unit-test imports. */
export const todoService = new TodoService(todoRepository, cacheRepository);

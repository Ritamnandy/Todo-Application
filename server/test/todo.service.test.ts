import assert from "node:assert/strict";
import test from "node:test";
import { TodoService } from "../src/modules/todo/todo.service.js";

const cache = () => ( {
    get: async () => null,
    set: async () => {},
    delete: async () => 0,
    keepAlive: async () => {},
} );

test("create forwards the owner and todo input to the repository", async () => {
    const expected = { id: "todo-1" };
    const calls: unknown[][] = [];
    const service = new TodoService({
        create: async (...args: unknown[]) => { calls.push(args); return expected as never; },
        getAll: async () => [],
        update: async () => null,
        delete: async () => false,
        filter: async () => ({ items: [], total: 0 }),
    }, cache());
    const input = { title: "Ship tests" } as never;
    assert.equal(await service.create("user-1", input), expected);
    assert.deepEqual(calls, [["user-1", input]]);
});

test("filter returns pagination metadata", async () => {
    const items = [{ id: "todo-1" }] as never[];
    const service = new TodoService({
        create: async () => ({} as never), getAll: async () => [], update: async () => null,
        delete: async () => false,
        filter: async () => ({ items, total: 21 }),
    }, cache());
    const result = await service.filter("user-1", { page: 2, pageSize: 10 } as never);
    assert.deepEqual(result, { items, pagination: { page: 2, pageSize: 10, total: 21, totalPages: 3 } });
});

test("update and delete report missing todos", async () => {
    const service = new TodoService({
        create: async () => ({} as never), getAll: async () => [], update: async () => null,
        delete: async () => false, filter: async () => ({ items: [], total: 0 }),
    }, cache());
    await assert.rejects(service.update("user-1", "missing", {} as never), /Todo not found/);
    await assert.rejects(service.delete("user-1", "missing"), /Todo not found/);
});

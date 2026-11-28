import assert from "node:assert/strict";
import test from "node:test";
import { UserService } from "../src/modules/user/user.service.js";

test("getCurrentUser fetches and caches a profile", async () => {
    const profile = { id: "user-1", fullName: "Sam" } as never;
    const cacheValues = new Map<string, string>();
    let repositoryReads = 0;
    const service = new UserService(
        { getProfile: async () => { repositoryReads++; return profile; }, updateProfile: async () => profile, updateProfileImage: async () => profile },
        { get: async key => cacheValues.get(key) ?? null, set: async (key, value) => { cacheValues.set(key, value); }, delete: async key => { cacheValues.delete(key); return 1; }, keepAlive: async () => {} },
    );
    assert.equal(await service.getCurrentUser("user-1"), profile);
    assert.deepEqual(await service.getCurrentUser("user-1"), profile);
    assert.equal(repositoryReads, 1);
});

test("getCurrentUser rejects when the profile does not exist", async () => {
    const service = new UserService(
        { getProfile: async () => null, updateProfile: async () => null, updateProfileImage: async () => null },
        { get: async () => null, set: async () => {}, delete: async () => 1, keepAlive: async () => {} },
    );
    await assert.rejects(service.getCurrentUser("missing"), /User not found/);
});

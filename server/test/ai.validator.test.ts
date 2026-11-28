import assert from "node:assert/strict";
import test from "node:test";
import { aiSchemas } from "../src/modules/ai/ai.validator.js";

test("AI chat accepts a message with a UUID conversation ID", () => {
    const input = {
        message: "What did I ask earlier?",
        conversationId: "4a8f4a1f-816a-40b5-a3e2-7f6a7140b242",
    };

    assert.deepEqual( aiSchemas.chat.parse( input ), input );
});

test("AI chat rejects malformed conversation IDs", () => {
    assert.equal(
        aiSchemas.chat.safeParse( {
            message: "Remember this",
            conversationId: "not-a-uuid",
        } ).success,
        false
    );
});

test("AI chat remains compatible with requests from older clients", () => {
    assert.deepEqual(
        aiSchemas.chat.parse( { message: "Show my tasks" } ),
        { message: "Show my tasks" }
    );
});

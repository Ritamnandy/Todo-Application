import assert from "node:assert/strict";
import test from "node:test";
import { EMAIL_RETRY_OPTIONS } from "../src/jobs/email.retry-options.js";

test("email sends are limited to three total attempts", () => {
    assert.equal(EMAIL_RETRY_OPTIONS.attempts, 3);
});

test("email retries use exponential backoff", () => {
    assert.deepEqual(EMAIL_RETRY_OPTIONS.backoff, {
        type: "exponential",
        delay: 5000,
    });
});

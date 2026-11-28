import assert from "node:assert/strict";
import test from "node:test";
import { verifyGoogleIdToken } from "../src/infrastructure/google/google.service.js";

test("Google verification reports missing configuration", async () => {
    const prior = process.env.GOOGLE_CLIENT_ID;
    delete process.env.GOOGLE_CLIENT_ID;
    try {
        await assert.rejects(verifyGoogleIdToken("placeholder"), /not configured/);
    } finally {
        if (prior === undefined) delete process.env.GOOGLE_CLIENT_ID;
        else process.env.GOOGLE_CLIENT_ID = prior;
    }
});

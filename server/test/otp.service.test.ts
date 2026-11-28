import assert from "node:assert/strict";
import test from "node:test";
import { OtpService } from "../src/modules/auth/otp.service.js";
import { otpCooldownKey, otpKey } from "../src/shared/utils/redis.key.js";

test("issue stores a hashed OTP and enforces the resend cooldown", async () => {
    const values = new Map<string, string>();
    const service = new OtpService({
        get: async key => values.get(key) ?? null,
        set: async (key, value) => { values.set(key, value); },
        delete: async key => Number(values.delete(key)),
        keepAlive: async () => {},
    });
    const issued = await service.issue("person@example.com");
    assert.equal(issued.ok, true);
    if (!issued.ok) return;
    const stored = values.get(otpKey("person@example.com"));
    assert.ok(stored);
    assert.notEqual(stored, issued.otp);
    const limited = await service.issue("person@example.com");
    assert.equal(limited.ok, false);
    if (!limited.ok) assert.ok(limited.retryAfterSeconds > 0);
});

test("verify rejects invalid codes and deletes a valid code after use", async () => {
    const values = new Map<string, string>();
    const service = new OtpService({
        get: async key => values.get(key) ?? null,
        set: async (key, value) => { values.set(key, value); },
        delete: async key => Number(values.delete(key)),
        keepAlive: async () => {},
    });
    assert.equal(await service.verify("person@example.com", "123"), false);
    const issued = await service.issue("person@example.com");
    if (!issued.ok) throw new Error("Expected OTP issuance");
    assert.equal(await service.verify("person@example.com", issued.otp), true);
    assert.equal(values.has(otpKey("person@example.com")), false);
    assert.equal(values.has(otpCooldownKey("person@example.com")), false);
});

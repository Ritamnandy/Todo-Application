import assert from "node:assert/strict";
import test from "node:test";
import { AuthService } from "../src/modules/auth/auth.service.js";
import { OtpService } from "../src/modules/auth/otp.service.js";
import { registerKey } from "../src/shared/utils/redis.key.js";

test("registerUser issues an OTP, stores registration data, and queues email", async () => {
    const values = new Map<string, string>();
    const calls: unknown[] = [];
    const cache = {
        get: async (key: string) => values.get(key) ?? null,
        set: async (key: string, value: string) => { values.set(key, value); },
        delete: async (key: string) => Number(values.delete(key)), keepAlive: async () => {},
    };
    const authRepository = {
        getUserByEmail: async () => null, setRefreshToken: async () => true,
        createUser: async () => null, logout: async () => true, getUserById: async () => null,
        setUserPassword: async () => true, getUserByGoogleId: async () => null, loginWithGoogle: async () => null,
        linkWithGoogle: async () => null,
    };
    const mail = { VerificationMail: async (data: unknown) => { calls.push(data); }, ResetPasswordMail: async () => {}, WellcomeMail: async () => {}, PasswordChangedMail: async () => {} };
    const service = new AuthService(cache, authRepository, mail, new OtpService(cache));
    const input = { fullName: "Sam Example", email: "sam@example.com", password: "long-password" };
    assert.deepEqual(await service.registerUser(input), { message: "OTP sent successfully , please verify your email" });
    const registrationData = JSON.parse(values.get(registerKey(input.email))!) as { fullName: string };
    assert.equal(registrationData.fullName, "Sam Example");
    assert.equal(calls.length, 1);
    await assert.rejects(service.registerUser(input), /already exists|wait/);
});

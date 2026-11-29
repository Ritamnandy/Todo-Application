import { authRepository } from "../../repository/auth.repository.js";
import { cacheRepository } from "../../repository/redis.repositoy.js";
import { emailQueueRepository } from "../../repository/email_queue.repository.js";
import { AuthService } from "./auth.service.js";
import { OtpService } from "./otp.service.js";

/** Production service wiring. Keep this out of unit-test imports. */
export const authServices = new AuthService(
    cacheRepository,
    authRepository,
    emailQueueRepository,
    new OtpService(cacheRepository),
);

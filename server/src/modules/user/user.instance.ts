import { cacheRepository } from "../../repository/redis.repositoy.js";
import { userRepository } from "../../repository/user.repository.js";
import { UserService } from "./user.service.js";

/** Production service wiring. Keep this out of unit-test imports. */
export const userService = new UserService(userRepository, cacheRepository);

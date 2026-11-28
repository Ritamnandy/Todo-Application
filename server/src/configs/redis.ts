
import { Redis } from "ioredis";
import { logger } from "../shared/utils/logger.js";

const connection = {
    url: process.env.REDIS_URL as string
}

const redis = new Redis( connection.url, {
    maxRetriesPerRequest: 3,
    connectTimeout: 10000,
    retryStrategy ( times )
    {
        return Math.min( times * 500, 5000 );
    },
} );

redis.on("connect", () => {
  logger.info("Redis connected successfully");
});

redis.on("error", (error) => {
  logger.error(`Redis Error: ${error.message}`);
});




export { redis, connection };
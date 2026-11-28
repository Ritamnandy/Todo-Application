


import { Queue } from "bullmq";
import { connection } from "../configs/redis.js";
import { QUEUE_NAME, SECOND_QUEUE_NAME } from "../constants.js";
import { EMAIL_RETRY_OPTIONS } from "./email.retry-options.js";

const defaultJobOptions = {
    ...EMAIL_RETRY_OPTIONS,
    removeOnComplete: { count: 1000 }, // keep last 1000, don't grow forever
    removeOnFail: { count: 1000 }
}

const FirstQueue = new Queue( QUEUE_NAME, {
    connection: {
        url: connection.url
    },
    defaultJobOptions
} )

const SecondQueue = new Queue( SECOND_QUEUE_NAME, {
    connection: {
        url: connection.url
    },
    defaultJobOptions
} )

export { FirstQueue, SecondQueue }

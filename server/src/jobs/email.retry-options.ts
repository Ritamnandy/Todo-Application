import type { JobsOptions } from "bullmq";

/** The initial send plus at most two retries. */
export const EMAIL_RETRY_OPTIONS: Pick<JobsOptions, "attempts" | "backoff"> = {
    attempts: 3,
    backoff: {
        type: "exponential",
        delay: 5000,
    },
};

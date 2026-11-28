import rateLimit, {
    ipKeyGenerator,
    type RateLimitInfo,
} from "express-rate-limit";
import { RedisStore, type RedisReply } from "rate-limit-redis";
import type { Request, Response, NextFunction } from "express";
import { redis } from "../../configs/redis.js";
import { logger } from "../utils/logger.js";
import { ApiError } from "../utils/apiError.js";

const isProduction = process.env.NODE_ENV === "production";

type RequestWithMeta = Request & {
    clientIp?: string;
    rateLimit?: RateLimitInfo;
    user?: { id?: string };
};

interface LimiterOptions
{
    windowMs: number;
    limit: number;
    label: string;
    skipSuccessfulRequests?: boolean;
    keyBy?: ( req: Request ) => string | undefined;
}

const getClientIp = ( req: Request ): string =>
    ( req as RequestWithMeta ).clientIp ?? req.ip ?? "unknown";

const ipKey = ( req: Request ): string => ipKeyGenerator( getClientIp( req ) );

/** Device ID sent by the Flutter app. Spoofable, so never the only limit. */
const DEVICE_ID_REGEX = /^[A-Za-z0-9_-]{8,64}$/;

const deviceKey = ( req: Request ): string | undefined =>
{
    const id = req.header( "x-device-id" );
    return id && DEVICE_ID_REGEX.test( id ) ? `device:${ id }` : undefined;
};

/** Per-account key (needs express.json() to run before the limiter). */
const emailKey = ( req: Request ): string | undefined =>
{
    const email = req.body?.email;
    return typeof email === "string" && email.length <= 254
        ? `email:${ email.trim().toLowerCase() }`
        : undefined;
};

/** Per-user key for authenticated routes (mount after your auth middleware). */
const userKey = ( req: Request ): string | undefined =>
{
    const id = ( req as RequestWithMeta ).user?.id;
    return id ? `user:${ id }` : undefined;
};

const createStore = ( label: string ) =>
    isProduction && redis
        ? new RedisStore( {
            prefix: `rl:${ label }:`,
            sendCommand: ( command: string, ...args: string[] ) =>
                redis.call( command, ...args ) as Promise<RedisReply>,
        } )
        : undefined;

const createLimiter = ( {
    windowMs,
    limit,
    label,
    skipSuccessfulRequests = false,
    keyBy,
}: LimiterOptions ) =>
{
    const store = createStore( label );

    return rateLimit( {
        windowMs,
        limit,
        standardHeaders: "draft-7",
        legacyHeaders: false,
        ...( store && { store } ), // key is omitted when store is undefined
        passOnStoreError: true,
        skipSuccessfulRequests,
        keyGenerator: ( req: Request ) => keyBy?.( req ) ?? ipKey( req ),
        handler: ( req: Request, _res: Response, next: NextFunction ) =>
        {
            // ...unchanged
        },
    } );
};

const TEN_MINUTES = 10 * 60 * 1000;
const FIFTEEN_MINUTES = 15 * 60 * 1000;

/* ---------- Global baselines ---------- */

/** Loose per-IP safety net (CGNAT-friendly). Mount globally. */
const apiLimiter = createLimiter( {
    windowMs: FIFTEEN_MINUTES,
    limit: 600,
    label: "api-ip",
} );

/** Per-user limit for authenticated routes. Mount after auth middleware. */
const userLimiter = createLimiter( {
    windowMs: FIFTEEN_MINUTES,
    limit: 300,
    label: "api-user",
    keyBy: userKey,
} );

/** AI requests can incur provider cost, so keep a tighter per-account budget. */
const aiLimiter = createLimiter( {
    windowMs: FIFTEEN_MINUTES,
    limit: 30,
    label: "ai-user",
    keyBy: userKey,
} );

/* ---------- Auth: layered (IP + device + account) ---------- */

const loginIpLimiter = createLimiter( {
    windowMs: TEN_MINUTES,
    limit: 30, // high because many mobile users share one IP
    label: "login-ip",
    skipSuccessfulRequests: true,
} );

const loginDeviceLimiter = createLimiter( {
    windowMs: TEN_MINUTES,
    limit: 10,
    label: "login-device",
    skipSuccessfulRequests: true,
    keyBy: deviceKey,
} );

const loginAccountLimiter = createLimiter( {
    windowMs: TEN_MINUTES,
    limit: 5, // brute force against one account, from any IP/device
    label: "login-account",
    skipSuccessfulRequests: true,
    keyBy: emailKey,
} );

const registerLimiter = createLimiter( {
    windowMs: 60 * 60 * 1000,
    limit: 20, // per IP per hour (shared carrier IPs)
    label: "register-ip",
} );

const registerDeviceLimiter = createLimiter( {
    windowMs: 60 * 60 * 1000,
    limit: 5,
    label: "register-device",
    keyBy: deviceKey,
} );

const verifyEmailLimiter = createLimiter( {
    windowMs: TEN_MINUTES,
    limit: 5, // OTP guessing, so keep this per account
    label: "verify-email",
    skipSuccessfulRequests: true,
    keyBy: emailKey,
} );

const resendCodeLimiter = createLimiter( {
    windowMs: TEN_MINUTES,
    limit: 3, // protects your email/SMS bill
    label: "resend-verification-code",
    keyBy: emailKey,
} );

const forgotPasswordLimiter = createLimiter( {
    windowMs: TEN_MINUTES,
    limit: 3,
    label: "forgot-password",
    keyBy: emailKey,
} );

const resetPasswordLimiter = createLimiter( {
    windowMs: TEN_MINUTES,
    limit: 10,
    label: "reset-password",
} );

const refreshTokenLimiter = createLimiter( {
    windowMs: TEN_MINUTES,
    limit: 30,
    label: "refresh-token",
} );

const googleAuthLimiter = createLimiter( {
    windowMs: TEN_MINUTES,
    limit: 30,
    label: "google-auth",
} );

/** Compose several limiters into one middleware: (a, b, c) run in order. */
const combine =
    ( ...limiters: ( ( req: Request, res: Response, next: NextFunction ) => unknown )[] ) =>
        ( req: Request, res: Response, next: NextFunction ) =>
        {
            const run = ( i: number ): void =>
            {
                if ( i === limiters.length ) return next();
                limiters[ i ]!( req, res, ( err?: unknown ) => ( err ? next( err ) : run( i + 1 ) ) );
            };
            run( 0 );
        };




const loginLimiter = combine( loginIpLimiter, loginDeviceLimiter, loginAccountLimiter );
const registerLimiters = combine( registerLimiter, registerDeviceLimiter );

export
{
    apiLimiter,
    userLimiter,
    aiLimiter,
    loginLimiter,
    registerLimiters as registerLimiter,
    verifyEmailLimiter,
    resendCodeLimiter,
    forgotPasswordLimiter,
    resetPasswordLimiter,
    refreshTokenLimiter,
    googleAuthLimiter,
};

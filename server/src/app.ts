import express, { type Request, type Response, type NextFunction, type Express } from "express";
import compression from "compression"
import helmet from "helmet"
import requestIp from "request-ip"
import { aiRouteLimiter, apiLimiter, todoRouteLimiter, userRouteLimiter } from "./shared/middlewares/rate_limit.middlewares.js";
import { requestLogger } from "./shared/middlewares/req_log.midlewares.js";
import { notFound } from "./shared/middlewares/notfound.middlewres.js";
import { errorHandler } from "./shared/middlewares/error.middlewares.js";
import morgan from "morgan";
import { authRouter } from "./routes/auth.routes.js";
import { todoRouter } from "./routes/todo.routes.js";
import { userRouter } from "./routes/user.routes.js";
import { aiRouter } from "./routes/ai.routes.js";
import rateLimit, { ipKeyGenerator } from "express-rate-limit"
import "./jobs/workers.jobs.js"
import { logger } from "./shared/utils/logger.js";
import { ApiError } from "./shared/utils/apiError.js";


const app: Express = express();

app.use( helmet() )

app.use( express.json( { limit: "30kb" } ) )

app.use( express.urlencoded( { extended: true, limit: "30kb" } ) )


app.use( compression() )

app.use( requestIp.mw() )
app.use( requestLogger )

app.use( morgan( "combined", {
    stream: {
        write: ( message: string ) => logger.info( message.trim() )
    }
} ) )

app.use( apiLimiter );
app.use( "/api/v1/todos", todoRouteLimiter );
app.use( "/api/v1/users", userRouteLimiter );
app.use( "/api/v1/ai", aiRouteLimiter );

app.use( express.static( "public" ) )

// global rate limiter
const globalRateLimiter = rateLimit( {
    windowMs: 5 * 60 * 1000, // 5 minutes
    max: 100, // limit each IP to 100 requests per windowMs
    legacyHeaders: false,
    standardHeaders: true,
    keyGenerator: ( req: Request ) =>
    {
        const clientIp = ( req as Request & { clientIp?: string } ).clientIp;
        return ipKeyGenerator( clientIp ?? req.ip ?? "unknown" );
    },
    handler: ( req: Request, res: Response, next: NextFunction ) =>
    {
        const clientIp = ( req as Request & { clientIp?: string } ).clientIp;
        logger.error( { ip: clientIp ?? req.ip ?? "unknown", path: req.path }, `too many request, please try again later` );
        next( ApiError.tooManyRequests( `too many request, please try again later` ) );
    }
} )

app.use( globalRateLimiter )


app.get( "/health", ( req, res ) =>
{
    res.status( 200 ).json( { message: "Server is running!" } );
} )



app.use( "/api/v1/auth", authRouter )
app.use( "/api/v1/todos", todoRouter )
app.use( "/api/v1/users", userRouter )
app.use( "/api/v1/ai", aiRouter )



app.use( notFound )

app.use( errorHandler )

export { app }

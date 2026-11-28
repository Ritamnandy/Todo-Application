import express, { type Express } from "express";
import compression from "compression"
import helmet from "helmet"
import requestIp from "request-ip"
import { apiLimiter } from "./shared/middlewares/rate_limit.widdlewares.js";
import { requestLogger } from "./shared/middlewares/req_log.midlewares.js";
import { notFound } from "./shared/middlewares/notfound.middlewres.js";
import { errorHandler } from "./shared/middlewares/error.middlewares.js";
import morgan from "morgan";
import { authRouter } from "./routes/auth.routes.js";
import { todoRouter } from "./routes/todo.routes.js";
import { userRouter } from "./routes/user.routes.js";
import { aiRouter } from "./routes/ai.routes.js";

import "./jobs/workers.jobs.js"
import { logger } from "./shared/utils/logger.js";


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

app.use( express.static( "public" ) )

app.use( "/api/v1", apiLimiter );
// Auth routes currently live at /auth (outside /api/v1), so apply the same
// baseline limit there as well.
app.use( "/auth", apiLimiter );
app.use( "/todos", apiLimiter );
app.use( "/users", apiLimiter );
app.use( "/ai", apiLimiter );


app.get( "/health", ( req, res ) =>
{
    res.status( 200 ).json( { message: "Server is running!" } );
} )


app.use( "/auth", authRouter )
app.use( "/api/v1/auth", authRouter )
app.use( "/todos", todoRouter )
app.use( "/users", userRouter )
app.use( "/ai", aiRouter )



app.use( notFound )

app.use( errorHandler )

export { app }

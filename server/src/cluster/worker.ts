import http from "node:http"
import { app } from "../app.js"
import { serverConfig } from "../configs/cluster.conf.js"
import { prisma } from "../configs/prisma.js";
import { closeAiCheckpointer } from "../modules/ai/ai.checkpointer.js";
import { logger } from "../shared/utils/logger.js";
import { READY_MESSAGE, type PrimaryMessage } from "./msg.js";

/**
 * WORKER: own DB connection + HTTP server.
 */

export async function runWorker (): Promise<void>
{
    let server: http.Server | undefined;
    let shuttingDown = false;

    const shutdown = async ( reason: string, exitCode = 0 ) =>
    {
        if ( shuttingDown ) return;
        shuttingDown = true;
        logger.info( `Worker ${ process.pid } shutting down (${ reason })` );

        const forceTimer = setTimeout( () =>
        {
            console.log('server stop!!!');
            logger.error( `Worker ${ process.pid } forced exit after timeout` );
            process.exit( 1 );
        }, serverConfig.shutdownTimeoutMs );
        forceTimer.unref();

        try
        {
            if ( server )
            {
                await new Promise<void>( ( resolve ) =>
                {
                    server!.close( () => resolve() ); // stop accepting new connections
                    server!.closeIdleConnections(); // drop idle keep-alive sockets
                } );
            }
            await closeAiCheckpointer();
            await prisma.$disconnect();
            clearTimeout( forceTimer );
            process.exit( exitCode );
        } catch ( err )
        {
            logger.error( `Error during worker shutdown: ${ err }` );
            process.exit( 1 );
        }
    };

    process.on( "message", ( msg: PrimaryMessage ) =>
    {
        if ( msg?.cmd === "shutdown" ) void shutdown( "primary request" );
    } );
    process.on( "SIGTERM", () => void shutdown( "SIGTERM" ) );
    process.on( "SIGINT", () => void shutdown( "SIGINT" ) );

    process.on( "unhandledRejection", ( reason ) =>
    {
        logger.error( `Unhandled rejection: ${ reason }` );
        void shutdown( "unhandledRejection", 1 );
    } );
    process.on( "uncaughtException", ( err ) =>
    {
        logger.error( `Uncaught exception: ${ err.stack ?? err }` );
        void shutdown( "uncaughtException", 1 );
    } );

    try
    {
        await prisma.$connect();

        server = http.createServer( app );
        server.keepAliveTimeout = serverConfig.keepAliveTimeoutMs;
        server.headersTimeout = serverConfig.headersTimeoutMs;
        server.requestTimeout = serverConfig.requestTimeoutMs;

        server.listen( serverConfig.port, () =>
        {
            console.log('server running!!!');
            
            process.send?.( READY_MESSAGE );
        } );

        server.on( "error", ( err ) =>
        {
            console.log('server stop!!!');
            logger.error( `Server error: ${ err }` );
            void shutdown( "server error", 1 );
        } );
    } catch ( error )
    {
        logger.error( `Worker ${ process.pid } failed to start: ${ error }` );
        process.exit( 1 );
    }
}

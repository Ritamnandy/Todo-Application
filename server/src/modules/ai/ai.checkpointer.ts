import { PostgresSaver } from "@langchain/langgraph-checkpoint-postgres";

let checkpointer: PostgresSaver | undefined;
let setupPromise: Promise<void> | undefined;

export async function getAiCheckpointer (): Promise<PostgresSaver>
{
    const connectionString = process.env.DATABASE_URL;
    if ( !connectionString )
    {
        throw new Error( "DATABASE_URL is required for AI conversation memory" );
    }

    checkpointer ??= PostgresSaver.fromConnString( connectionString );
    const currentCheckpointer = checkpointer;
    setupPromise ??= currentCheckpointer.setup().catch( ( error: unknown ) =>
    {
        setupPromise = undefined;
        throw error;
    } );
    await setupPromise;
    return currentCheckpointer;
}

export async function closeAiCheckpointer (): Promise<void>
{
    const currentCheckpointer = checkpointer;
    checkpointer = undefined;
    setupPromise = undefined;
    await currentCheckpointer?.end();
}

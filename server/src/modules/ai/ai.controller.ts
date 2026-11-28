import type { Request, Response } from "express";
import { createTodoAgent } from "./agents/todo.agents.js";
import { getAiCheckpointer } from "./ai.checkpointer.js";
import { asyncHandler } from "../../shared/utils/asyncHandler.js";
import { ApiError } from "../../shared/utils/apiError.js";
import { ApiResponse } from "../../shared/utils/apiResponse.js";
import { logger } from "../../shared/utils/logger.js";

const chatWithAI = asyncHandler( async ( req: Request, res: Response ) =>
{
    const userId = req.user?.id;
    if ( typeof userId !== "string" || userId.length === 0 )
    {
        throw ApiError.unauthorized( "Unauthorized request" );
    }

    try
    {
        const checkpointer = await getAiCheckpointer();
        const agent = createTodoAgent( userId, checkpointer );
        const threadId = `${ userId }:${ req.body.conversationId ?? "legacy" }`;
        const result = await agent.invoke( {
            messages: [ { role: "user", content: req.body.message } ],
        }, {
            configurable: { thread_id: threadId },
            recursionLimit: 8,
        } );
        const lastMessage = result.messages?.at( -1 );
        const content = lastMessage?.content;
        const response = typeof content === "string" ? content : JSON.stringify( content ?? "" );
        return res.status( 200 ).json( ApiResponse.ok( "AI response generated", { message: response } ) );
    } catch ( error )
    {
        if ( error instanceof ApiError ) throw error;
        logger.error( { userId, error }, "Todo AI request failed" );
        throw new ApiError( 503, "AI assistant is temporarily unavailable", [], true );
    }
} );

export { chatWithAI };

import { z } from "zod";

export const aiSchemas = {
    chat: z.object( {
        message: z.string().trim().min( 1 ).max( 2_000 ),
        conversationId: z.uuid().optional(),
    } ).strict(),
};

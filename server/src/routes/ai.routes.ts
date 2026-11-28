import { Router } from "express";
import { chatWithAI } from "../modules/ai/ai.controller.js";
import { aiSchemas } from "../modules/ai/ai.validator.js";
import { verifyJwt } from "../shared/middlewares/auth.middlewares.js";
import { validate } from "../shared/middlewares/validate.middlewares.js";

const aiRouter = Router();


aiRouter.use( verifyJwt );
aiRouter.post( "/chat", validate( aiSchemas.chat ), chatWithAI );

export { aiRouter };

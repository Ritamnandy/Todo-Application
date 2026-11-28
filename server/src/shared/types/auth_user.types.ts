
import type { Request } from "express";
import type { JwtPayload } from "./payload.js";

export interface AuthenticatedRequest extends Request
{
    user: JwtPayload;
}
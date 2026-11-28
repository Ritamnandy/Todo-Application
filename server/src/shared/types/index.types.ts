import type { NextFunction, Request, Response } from "express"


type Handler = (
    req: Request,
    res: Response,
    next: NextFunction
) => Promise<unknown>



export type { Handler }
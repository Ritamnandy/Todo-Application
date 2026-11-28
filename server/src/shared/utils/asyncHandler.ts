

import type { Handler } from "../types/index.types.js"
import type { Request, Response, NextFunction } from "express"

const asyncHandler = ( func: Handler ) =>
{
    return ( req: Request, res: Response, next: NextFunction ) =>
    {
        Promise.resolve( func( req, res, next ) ).catch( next )
    }
}

export { asyncHandler }
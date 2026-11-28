
import jwt from "jsonwebtoken";
import type { Request, Response, NextFunction } from "express";
import { asyncHandler } from "../utils/asyncHandler.js";
import { ApiError } from "../utils/apiError.js";
import type { JwtPayload } from "../types/payload.js";
import type { UserModel } from "../../../generated/prisma/models.js";
import { authRepository } from "../../repository/auth.repository.js";
import { logger } from "../utils/logger.js";
import { Tokens } from "../../configs/env.js";

const extractTokenFromHeader = ( request: Request ): string | undefined =>
{
    const headerToken = request.header( 'Authorization' )
    if ( !headerToken )
    {
        return undefined
    }
    const [ type, token ] = headerToken.split( ' ' )
    if ( type !== 'Bearer' )
    {
        return undefined;
    }
    return token;
}


export const verifyJwt = asyncHandler( async ( req: Request, res: Response, next: NextFunction ) =>
{
    try
    {
        const token = extractTokenFromHeader( req )
        if ( !token )
        {
            throw ApiError.unauthorized( "Unauthorized request", [ " accessToken not found " ] )
        }
        const decodedToken: JwtPayload = jwt.verify( token, Tokens.accessTokenSecret ) as JwtPayload;
        const user: UserModel | null = await authRepository.getUserById( decodedToken?.id );
        if ( !user || !user.isVerified )
        {
            throw ApiError.unauthorized( "Unauthorized request", [ "User not found" ] );
        }
        req.user = {
            email: user.email,
            id: user.id
        };
        next();


    } catch ( error )
    {
        if ( error instanceof jwt.TokenExpiredError )
        {
            logger.error( { error: error.message }, "Token expired" );

        } else if ( error instanceof jwt.JsonWebTokenError )
        {
            logger.warn( { message: error.message }, "Invalid or tampered access token" );
        } else
        {
            logger.error( { message: ( error as Error ).message }, "Error verifying access token" )

        }
        throw ApiError.unauthorized( "Unauthorized request", [ "Unauthorized request please login or signup " ] )
    }
} )

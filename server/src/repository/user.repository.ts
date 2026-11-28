import { PrismaClientKnownRequestError } from "@prisma/client/runtime/client";
import { prisma } from "../configs/prisma.js";
import type { IUserProfileRepository, PublicUser } from "../shared/interface/user.repository.types.js";
import type { UpdateProfileInput } from "../modules/user/user.validator.js";
import { ApiError } from "../shared/utils/apiError.js";
import { logger } from "../shared/utils/logger.js";

const publicUserSelect = {
    id: true,
    fullName: true,
    email: true,
    profileImage: true,
    isVerified: true,
    createdAt: true,
    updatedAt: true,
} as const;

class UserRepository implements IUserProfileRepository
{
    private handleError ( error: unknown, context: string ): never
    {
        if ( error instanceof PrismaClientKnownRequestError )
        {
            if ( error.code === "P2002" ) throw ApiError.conflict( "An account with this email already exists" );
            if ( error.code === "P2025" ) throw ApiError.notFound( "User not found" );
            logger.error( { context, code: error.code, error: error.message }, "User database operation failed" );
        } else
        {
            logger.error( { context, error }, "User database operation failed" );
        }
        throw ApiError.internalServerError( "User operation failed. Please try again later." );
    }

    async getProfile ( userId: string ): Promise<PublicUser | null>
    {
        try
        {
            return await prisma.user.findUnique( { where: { id: userId }, select: publicUserSelect } );
        } catch ( error )
        {
            this.handleError( error, "getProfile" );
        }
    }

    async updateProfile ( userId: string, input: UpdateProfileInput ): Promise<PublicUser | null>
    {
        try
        {
            return await prisma.user.update( {
                where: { id: userId },
                data: {
                    ...( input.fullName !== undefined && { fullName: input.fullName } ),
                    ...( input.email !== undefined && { email: input.email } ),
                },
                select: publicUserSelect,
            } );
        } catch ( error )
        {
            this.handleError( error, "updateProfile" );
        }
    }

    async updateProfileImage ( userId: string, profileImage: string ): Promise<PublicUser | null>
    {
        try
        {
            return await prisma.user.update( {
                where: { id: userId },
                data: { profileImage },
                select: publicUserSelect,
            } );
        } catch ( error )
        {
            this.handleError( error, "updateProfileImage" );
        }
    }
}

export const userRepository = new UserRepository();

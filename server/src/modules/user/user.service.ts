import type { ICacheRepository } from "../../shared/interface/redis.repository.types.js";
import type { IUserProfileRepository, PublicUser } from "../../shared/interface/user.repository.types.js";
import type { UpdateProfileInput } from "./user.validator.js";
import { userRepository } from "../../repository/user.repository.js";
import { cacheRepository } from "../../repository/redis.repositoy.js";
import { profileKey, PROFILE_DATA_EXPIRY } from "../../shared/utils/redis.key.js";
import { logger } from "../../shared/utils/logger.js";
import { ApiError } from "../../shared/utils/apiError.js";
import { deleteImage, uploadImage } from "../../shared/utils/images_upload.js";

type ProfileImageFile = { buffer: Buffer; originalname: string };

export class UserService
{
    constructor (
        private readonly repository: IUserProfileRepository,
        private readonly cache: ICacheRepository,
    ) { }

    private async clearCachedProfile ( userId: string ): Promise<void>
    {
        try
        {
            await this.cache.delete( profileKey( userId ) );
        } catch ( error )
        {
            // The cache is an optimization; the database remains authoritative.
            logger.warn( { userId, error }, "Could not invalidate user profile cache" );
        }
    }

    async getCurrentUser ( userId: string ): Promise<PublicUser>
    {
        const key = profileKey( userId );
        try
        {
            const cached = await this.cache.get( key );
            if ( cached )
            {
                try
                {
                    return JSON.parse( cached ) as PublicUser;
                } catch
                {
                    await this.cache.delete( key );
                    logger.warn( { userId }, "Discarded invalid cached user profile" );
                }
            }
        } catch ( error )
        {
            logger.warn( { userId, error }, "User profile cache unavailable; reading from database" );
        }

        const user = await this.repository.getProfile( userId );
        if ( !user ) throw ApiError.notFound( "User not found" );

        try
        {
            await this.cache.set( key, JSON.stringify( user ), PROFILE_DATA_EXPIRY );
        } catch ( error )
        {
            logger.warn( { userId, error }, "Could not cache user profile" );
        }
        return user;
    }

    async updateProfile ( userId: string, input: UpdateProfileInput ): Promise<PublicUser>
    {
        const user = await this.repository.updateProfile( userId, input );
        if ( !user ) throw ApiError.notFound( "User not found" );
        await this.clearCachedProfile( userId );
        return user;
    }

    async uploadProfileImage ( userId: string, file: ProfileImageFile ): Promise<PublicUser>
    {
        let uploaded: Awaited<ReturnType<typeof uploadImage>>;
        try
        {
            uploaded = await uploadImage( file.buffer, file.originalname, {
                folder: `/avatars/${ userId }`,
                width: 512,
                height: 512,
                quality: 82,
            } );
        } catch ( error )
        {
            logger.error( { userId, error }, "Profile image upload failed" );
            throw ApiError.internalServerError( "Could not upload profile image" );
        }

        try
        {
            const user = await this.repository.updateProfileImage( userId, uploaded.url );
            if ( !user )
            {
                throw ApiError.notFound( "User not found" );
            }
            await this.clearCachedProfile( userId );
            return user;
        } catch ( error )
        {
            await deleteImage( uploaded.fileId );
            throw error;
        }
    }
}

export const userService = new UserService( userRepository, cacheRepository );

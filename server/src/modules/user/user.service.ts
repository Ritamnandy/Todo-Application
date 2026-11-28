import { randomUUID } from "node:crypto";
import { extname, join } from "node:path";
import { tmpdir } from "node:os";
import { unlink, writeFile } from "node:fs/promises";
import type { ICacheRepository } from "../../shared/interface/redis.repository.types.js";
import type { IUserProfileRepository, PublicUser } from "../../shared/interface/user.repository.types.js";
import type { UpdateProfileInput } from "./user.validator.js";
import { userRepository } from "../../repository/user.repository.js";
import { cacheRepository } from "../../repository/redis.repositoy.js";
import { userProfileCacheKey, PROFILE_DATA_EXPIRY } from "../../shared/utils/redis.key.js";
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
            await this.cache.delete( userProfileCacheKey( userId ) );
        } catch ( error )
        {
            // The cache is an optimization; the database remains authoritative.
            logger.warn( { userId, error }, "Could not invalidate user profile cache" );
        }
    }

    async getCurrentUser ( userId: string ): Promise<PublicUser>
    {
        const key = userProfileCacheKey( userId );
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
        const extension = extname( file.originalname ).replace( /[^.a-zA-Z0-9]/g, "" ) || ".img";
        const imagePath = join( tmpdir(), `avatar-${ randomUUID() }${ extension }` );
        let uploaded: Awaited<ReturnType<typeof uploadImage>>;
        try
        {
            await writeFile( imagePath, file.buffer, { flag: "wx" } );
            uploaded = await uploadImage( imagePath );
            if ( !uploaded ) throw new Error( "Cloudinary did not return an uploaded image" );
        } catch ( error )
        {
            logger.error( { userId, error }, "Profile image upload failed" );
            throw ApiError.internalServerError( "Could not upload profile image" );
        } finally
        {
            // The upload helper also removes the file; this covers write/upload failures.
            await unlink( imagePath ).catch( () => {} );
        }

        try
        {
            const user = await this.repository.updateProfileImage( userId, uploaded.secure_url );
            if ( !user )
            {
                throw ApiError.notFound( "User not found" );
            }
            await this.clearCachedProfile( userId );
            return user;
        } catch ( error )
        {
            try
            {
                await deleteImage( uploaded.public_id );
            } catch ( cleanupError )
            {
                logger.warn( { userId, publicId: uploaded.public_id, cleanupError }, "Could not remove profile image after profile update failed" );
            }
            throw error;
        }
    }
}

export const userService = new UserService( userRepository, cacheRepository );

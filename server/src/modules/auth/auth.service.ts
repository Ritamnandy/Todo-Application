import type { JwtPayload, JwtRefreshPayload } from "../../shared/types/payload.js";
import jwt, { type Secret, type SignOptions } from "jsonwebtoken";

import type { ICacheRepository } from "../../shared/interface/redis.repository.types.js";
import type { IUserRepository } from "../../shared/interface/auth.repocitory.types.js";
import type { IEmailQueueRepository } from "../../shared/interface/email_queue.repository.types.js";
import { Tokens } from "../../configs/env.js";
import { ApiError } from "../../shared/utils/apiError.js";
import { comparePassword, createHashData, createRowToken, hashPassword, ResetPasswordLink, safeEqual } from "../../constants.js";
import { logger } from "../../shared/utils/logger.js";
import { authRepository } from "../../repository/auth.repository.js";
import { cacheRepository } from "../../repository/redis.repositoy.js";
import { emailQueueRepository } from "../../repository/email_queue.repository.js";
import type { ForgetPasswordInput, LoginInput, RegisterInput, ResendCodeInput, ResetPasswordInput, VerificationInput } from "./auth.validator.js";
import { REGISTER_DATA_EXPIRY, RESET_TOKEN_EXPIRY, otpCooldownKey, otpKey, registerKey, resetTokenKey, userProfileCacheKey } from "../../shared/utils/redis.key.js";
import { OtpService } from "./otp.service.js";
import type { GoogleOauthBody } from "../../shared/types/googleauthbody.types.js";

export class AuthService
{

    constructor (
        private readonly redisService: ICacheRepository,
        private readonly authRepository: IUserRepository,
        private readonly mailsService: IEmailQueueRepository,
        private readonly otpService: OtpService
    ) { }

    private createPayLoad ( payload: JwtRefreshPayload ): { jwt: JwtPayload, refresh: JwtRefreshPayload }
    {
        const jwt: JwtPayload = {
            id: payload.id,
            email: payload.email,
        }
        const refresh: JwtRefreshPayload = {
            id: payload.id,
            email: payload.email,
        }
        return { jwt, refresh };
    }

    private async genarateTokenPair ( jwtpayload: JwtPayload, refreshTokenPaload: JwtRefreshPayload ): Promise<{ accessToken: string, refreshToken: string }>
    {
        const accessToken = await jwt.sign( jwtpayload as JwtPayload, Tokens.accessTokenSecret as Secret, { expiresIn: Tokens.accessTokenExpiresIn } as SignOptions )

        const refreshToken = await jwt.sign( refreshTokenPaload, Tokens.refreshTokenSecret as Secret, { expiresIn: Tokens.refreshTokenExpiresIn } as SignOptions )
        const refreshTokenSet = await this.authRepository.setRefreshToken( refreshTokenPaload.id, createHashData( refreshToken ) )
        if ( !refreshTokenSet )
        {
            throw ApiError.internalServerError( "Failed to set refresh token" )
        }
        return { accessToken, refreshToken };
    }

    private async decodeRefreshToken ( refreshToken: string ): Promise<JwtRefreshPayload>
    {
        try
        {
            const response: unknown = jwt.verify( refreshToken, Tokens.refreshTokenSecret as Secret, { algorithms: [ 'HS256' ] } )
            if ( typeof response !== 'object' || response === null ||
                typeof ( response as Record<string, unknown> ).id !== 'string' ||
                typeof ( response as Record<string, unknown> ).email !== 'string' )
            {
                throw ApiError.unauthorized( 'Invalid refresh token' )
            }
            return { id: ( response as JwtRefreshPayload ).id, email: ( response as JwtRefreshPayload ).email }
        } catch ( error )
        {
            if ( error instanceof jwt.TokenExpiredError )
            {
                throw ApiError.unauthorized( 'Refresh token expired' )
            }
            if ( error instanceof jwt.JsonWebTokenError )
            {
                throw ApiError.unauthorized( `Invalid refresh token` )
            }
            if ( error instanceof jwt.NotBeforeError )
            {
                throw ApiError.unauthorized( `Refresh token not yet valid` )
            }
            logger.error( error instanceof Error ? error.message : error, 'Error decoding refresh token:' )
            throw ApiError.unauthorized( 'Invalid refresh token' )
        }
    }

    async registerUser ( data: RegisterInput )
    {
        const existingUser = await this.authRepository.getUserByEmail( data.email )
        if ( existingUser )
        {
            throw ApiError.conflict( 'User with this email already exists' )
        }
        const otpResult = await this.otpService.issue( data.email );
        if ( !otpResult.ok )
        {
            throw ApiError.tooManyRequests( `Please wait ${ otpResult.retryAfterSeconds } seconds before requesting another code` );
        }
        const { otp } = otpResult;
        const passwordHash = await hashPassword( data.password );
        await Promise.all( [
            this.redisService.set( registerKey( data.email ), JSON.stringify( { ...data, password: passwordHash } ), REGISTER_DATA_EXPIRY ),
            this.mailsService.VerificationMail( {
                name: data.fullName,
                toEmail: data.email,
                otp
            } )
        ] )
        logger.info( { email: data.email }, "User registration issued" )
        return {
            message: "OTP sent successfully , please verify your email"
        }
    }

    async resendOtpCode ( data: ResendCodeInput )
    {
        const cacheUser = await this.redisService.get( registerKey( data.email ) )
        if ( !cacheUser )
        {
            throw ApiError.badRequest( 'Sign Up Session expired, please register again' )
        }

        let fullName: string;
        try
        {
            const registrationData = JSON.parse( cacheUser ) as { fullName?: unknown };
            if ( typeof registrationData.fullName !== 'string' ) throw new Error( 'Registration name missing' );
            fullName = registrationData.fullName;
        }
        catch
        {
            throw ApiError.badRequest( 'Sign Up Session is invalid, please register again' );
        }

        const otpResult = await this.otpService.issue( data.email );
        if ( !otpResult.ok )
        {
            throw ApiError.tooManyRequests( `Please wait ${ otpResult.retryAfterSeconds } seconds before requesting another OTP` );
        }

        const { otp } = otpResult;
        await this.mailsService.VerificationMail( {
            name: fullName,
            toEmail: data.email,
            otp,
        } )
        logger.info( { email: data.email }, 'Verification OTP resent' );
        return {
            message: 'OTP resent successfully , please verify your email'
        }
    }


    async verifyAndCreateUser ( data: VerificationInput )
    {
        const cacheUser = await this.redisService.get( registerKey( data.email ) )
        if ( !cacheUser )
        {
            throw ApiError.badRequest( 'Your sign-up session has expired. Please register again.' )
        }

        let registrationData: RegisterInput;
        try
        {
            const parsed: unknown = JSON.parse( cacheUser );
            if ( typeof parsed !== 'object' || parsed === null ) throw new Error( 'Invalid registration data' );
            const candidate = parsed as Partial<RegisterInput>;
            if ( typeof candidate.email !== 'string' || candidate.email !== data.email ||
                typeof candidate.fullName !== 'string' || typeof candidate.password !== 'string' )
            {
                throw new Error( 'Invalid registration data' );
            }
            registrationData = candidate as RegisterInput;
        }
        catch
        {
            throw ApiError.badRequest( 'Your sign-up session is invalid. Please register again.' );
        }

        if ( !await this.redisService.get( otpKey( data.email ) ) )
        {
            throw ApiError.badRequest( 'Your verification code has expired. Please request a new one.' );
        }

        if ( !await this.otpService.verify( data.email, data.otp ) )
        {
            throw ApiError.badRequest( 'The verification code is invalid. Please check it and try again.' );
        }

        const createdUser = await this.authRepository.createUser( {
            email: data.email,
            fullName: registrationData.fullName,
            password: registrationData.password,
        } )
        if ( !createdUser )
        {
            throw ApiError.internalServerError( 'We could not complete your registration. Please try again.' );
        }

        const { jwt, refresh } = this.createPayLoad( {
            id: createdUser.id,
            email: createdUser.email,
        } )

        const tokenPair = await this.genarateTokenPair( jwt, refresh )
        const { accessToken, refreshToken } = tokenPair

        await Promise.all( [
            this.redisService.delete( registerKey( data.email ) ),
            this.redisService.delete( otpKey( data.email ) ),
            this.redisService.delete( otpCooldownKey( data.email ) ),
            this.mailsService.WellcomeMail( {
                name: createdUser.fullName,
                toEmail: createdUser.email
            } )
        ] )


        logger.info( { email: createdUser.email }, 'User registered successfully' )
        return {
            message: 'User registered successfully',
            data: {
                id: createdUser.id,
                name: createdUser.fullName,
                email: createdUser.email,
                avatar: createdUser.profileImage,
                accessToken: accessToken,
                refreshToken: refreshToken
            }
        }
    }


    async loginUser ( data: LoginInput )
    {
        const result = await this.authRepository.getUserByEmail( data.email )
        if ( !result )
        {
            throw ApiError.badRequest( 'User with this email does not exist' )
        }

        const isPasswordValid = await comparePassword( {
            password: data.password,
            hashedPassword: result.passwordHash || '',
        } )
        if ( !isPasswordValid )
        {
            throw ApiError.badRequest( 'Invalid credentials,Please check your password or email' )
        }

        const { jwt, refresh } = this.createPayLoad( {
            id: result.id,
            email: result.email,

        } )

        const tokenPair = await this.genarateTokenPair( jwt, refresh )
        if ( !tokenPair )
        {
            throw ApiError.internalServerError( 'Failed to generate token pair, please try again later' )
        }
        const { accessToken, refreshToken } = tokenPair



        logger.info( { email: result.email }, `User logged in successfully`, )
        return {
            message: 'User logged in successfully',
            data: {
                id: result.id,
                name: result.fullName,
                email: result.email,
                avatar: result.profileImage,
                accessToken: accessToken,
                refreshToken: refreshToken
            }
        }
    }

    async logout ( userId: string )
    {
        const result = await this.authRepository.logout( userId )
        if ( !result )
        {
            throw ApiError.internalServerError( 'Failed to logout, please try again later' )
        }
        await this.redisService.delete( userProfileCacheKey( userId ) )
        logger.info( { userId }, 'User logged out successfully' )
        return {
            message: 'User logged out successfully',
        }
    }

    async refreshAccessToken ( refreshTokenData: string )
    {
        const decodedToken = await this.decodeRefreshToken( refreshTokenData )
        const result = await this.authRepository.getUserByEmail( decodedToken.email )
        if ( !result || !result.refreshToken )
        {
            throw ApiError.unauthorized( 'Invalid or expired refresh token' )
        }
        if ( !safeEqual( createHashData( refreshTokenData ), result.refreshToken ) )
        {
            // Valid signature but not the current token => rotated token reused
            await this.authRepository.logout( result.id )
            logger.warn( `Refresh token reuse detected for user ${ result.email }` )
            throw ApiError.unauthorized( 'Invalid or expired refresh token' )
        }

        const { jwt, refresh } = this.createPayLoad( {
            id: result.id,
            email: result.email,
        } )

        const tokenPair = await this.genarateTokenPair( jwt, refresh )
        if ( !tokenPair )
        {
            throw ApiError.internalServerError( 'Failed to generate token pair, please try again later' )
        }
        const { accessToken, refreshToken } = tokenPair
        logger.info( { email: result.email }, 'Refreshed access token' )

        return {
            message: 'Access token refreshed successfully',
            data: {
                accessToken: accessToken,
                refreshToken: refreshToken
            }
        }
    }


    // for mobile app not for web app
    async forgotPassword ( data: ForgetPasswordInput )
    {
        const response = {
            message: 'If an account exists with this email, a password reset link has been sent.',
        }
        const result = await this.authRepository.getUserByEmail( data.email )
        if ( !result )
        {
            return response
        }

        const rowToken = createRowToken()
        const hashedToken = createHashData( rowToken )

        await Promise.all( [
            this.redisService.set( resetTokenKey( hashedToken ), result.email, RESET_TOKEN_EXPIRY ),
            this.mailsService.ResetPasswordMail( {
                link: ResetPasswordLink( rowToken ),
                toEmail: result.email,
                name: result.fullName
            } )
        ] )
        logger.info( { email: result.email }, 'Reset password link sent' )
        return response
    }

    async resetPassword ( data: ResetPasswordInput )
    {
        const hashedToken = createHashData( data.token )
        const cachedEmail = await this.redisService.get( resetTokenKey( hashedToken ) )
        if ( !cachedEmail )
        {
            throw ApiError.badRequest( 'Invalid or expired reset token' )
        }
        const result = await this.authRepository.getUserByEmail( cachedEmail )
        if ( !result )
        {
            throw ApiError.badRequest( 'Invalid or expired reset token' )
        }
        const hashedPassword = await hashPassword( data.password )
        const response = await this.authRepository.setUserPassword( result.id, hashedPassword )
        if ( !response )
        {
            throw ApiError.badRequest( 'Failed to reset password, please try again later' )
        }

        const loggedOut = await this.authRepository.logout( result.id )
        if ( !loggedOut )
        {
            throw ApiError.internalServerError( 'Password was changed but active sessions could not be revoked' )
        }

        await Promise.all( [
            this.redisService.delete( resetTokenKey( hashedToken ) ),
            this.mailsService.PasswordChangedMail( {
                name: result.fullName,
                toEmail: result.email
            } )
        ] )
        logger.info( { email: result.email }, 'Password reset successfully' )
        return {
            message: 'Password reset successfully'
        }
    }

    async googleLogin ( data: GoogleOauthBody )
    {
        let isNewUser = false

        if ( !data.isEmailVerified )
        {
            throw ApiError.unauthorized( 'Google account email is not verified' )
        }

        let user = await this.authRepository.getUserByGoogleId( data.googleId )

        if ( !user )
        {
            const existing = await this.authRepository.getUserByEmail( data.email )

            if ( existing )
            {
                if ( existing.googleId && existing.googleId !== data.googleId )
                {
                    throw ApiError.conflict( 'This email is linked to a different Google account' )
                }
                // linkWithGoogle should: set googleId, mark isVerified = true,
                // and invalidate password/sessions if account was unverified
                user = await this.authRepository.linkWithGoogle( existing.id, data.googleId )
            } else
            {
                try
                {
                    user = await this.authRepository.loginWithGoogle( data )
                    isNewUser = true
                } catch ( error )
                {
                    user = await this.authRepository.getUserByGoogleId( data.googleId )
                    if ( !user )
                    {
                        logger.error( { err: error }, 'Google signup failed' )
                        throw ApiError.badRequest( 'Could not sign in with Google' )
                    }
                }
            }
        }
        if ( !user )
        {
            throw ApiError.badRequest( 'Could not sign in with Google,Please try again later' )
        }

        if ( !user.isVerified )
        {
            throw ApiError.forbidden( 'This account is not verified' )
        }

        const { jwt, refresh } = this.createPayLoad( { id: user.id, email: user.email } )
        const tokenPair = await this.genarateTokenPair( jwt, refresh )
        if ( !tokenPair )
        {
            throw ApiError.badRequest( 'Failed to generate token pair, please try again later' )
        }

        if ( isNewUser )
        {
            try
            {
                await this.mailsService.WellcomeMail(
                    {
                        name: user.fullName,
                        toEmail: user.email
                    }
                )
            } catch ( err )
            {
                logger.error( { userId: user.id, err }, 'Failed to send welcome mail' )
            }
        }

        logger.info( { userId: user.id }, 'User logged in with Google' )

        return {
            success: true,
            message: 'User logged in successfully',
            data: {
                id: user.id,
                name: user.fullName,
                email: user.email,
                avatar: user.profileImage,
                accessToken: tokenPair.accessToken,
                refreshToken: tokenPair.refreshToken
            }
        }
    }




}

export const authServices = new AuthService( cacheRepository, authRepository, emailQueueRepository, new OtpService( cacheRepository ) );

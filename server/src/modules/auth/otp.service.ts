import { createHmac, timingSafeEqual } from "node:crypto";
import type { ICacheRepository } from "../../shared/interface/redis.repository.types.js";
import { OTP_EXPIRY, OTP_RESEND_COOLDOWN, otpCooldownKey, otpKey } from "../../shared/utils/redis.key.js";
import { generateOtp } from "../../constants.js";
import { Tokens } from "../../configs/env.js";

const hashOtp = ( email: string, otp: string ): string =>
    createHmac( "sha256", Tokens.accessTokenSecret )
        .update( `${ email }:${ otp }` )
        .digest( "hex" );

const safeEqualHash = ( a: string, b: string ): boolean =>
{
    const aBuffer = Buffer.from( a, "hex" );
    const bBuffer = Buffer.from( b, "hex" );
    return aBuffer.length === bBuffer.length && timingSafeEqual( aBuffer, bBuffer );
};

export type OtpIssueResult =
    | { ok: true; otp: string }
    | { ok: false; retryAfterSeconds: number };

/** OTP storage backed by the application's Redis cache repository. */
export class OtpService
{
    constructor ( private readonly redisService: ICacheRepository ) { }

    async issue ( email: string ): Promise<OtpIssueResult>
    {
        const issuedAt = await this.redisService.get( otpCooldownKey( email ) );
        if ( issuedAt )
        {
            const elapsedSeconds = Math.floor( ( Date.now() - Number( issuedAt ) ) / 1000 );
            if ( Number.isFinite( elapsedSeconds ) && elapsedSeconds < OTP_RESEND_COOLDOWN )
            {
                return { ok: false, retryAfterSeconds: OTP_RESEND_COOLDOWN - elapsedSeconds };
            }
        }

        const otp = generateOtp();
        await Promise.all( [
            this.redisService.set( otpKey( email ), hashOtp( email, otp ), OTP_EXPIRY ),
            this.redisService.set( otpCooldownKey( email ), Date.now().toString(), OTP_RESEND_COOLDOWN ),
        ] );
        return { ok: true, otp };
    }

    async verify ( email: string, submittedOtp: string ): Promise<boolean>
    {
        if ( !/^\d{6}$/.test( submittedOtp ) ) return false;
        const storedOtp = await this.redisService.get( otpKey( email ) );
        if ( !storedOtp || !safeEqualHash( storedOtp, hashOtp( email, submittedOtp ) ) ) return false;

        await this.redisService.delete( otpKey( email ) );
        await this.redisService.delete( otpCooldownKey( email ) );
        return true;
    }
}

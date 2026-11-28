import { OAuth2Client } from "google-auth-library";
import { ApiError } from "../../shared/utils/apiError.js";
import type { GoogleOauthBody } from "../../shared/types/googleauthbody.types.js";

const client = new OAuth2Client();

/** Verifies Google's signed token and returns claims from that verified token. */
export const verifyGoogleIdToken = async ( idToken: string ): Promise<GoogleOauthBody> =>
{
    const audience = process.env.GOOGLE_CLIENT_ID;
    if ( !audience )
    {
        throw ApiError.internalServerError( "Google sign-in is not configured" );
    }

    try
    {
        const ticket = await client.verifyIdToken( { idToken, audience } );
        const payload = ticket.getPayload();
        if ( !payload?.sub || !payload.email || !payload.email_verified )
        {
            throw ApiError.unauthorized( "Google account could not be verified" );
        }
        return {
            googleId: payload.sub,
            email: payload.email.trim().toLowerCase(),
            name: payload.name?.trim() || payload.email,
            profileImage: payload.picture ?? null,
            isEmailVerified: payload.email_verified,
        };
    } catch ( error )
    {
        if ( error instanceof ApiError ) throw error;
        // Do not expose token contents or Google verification details to clients.
        throw ApiError.unauthorized( "Invalid or expired Google ID token" );
    }
};

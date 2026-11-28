
export const Tokens = {
    accessTokenSecret: ( process.env.JWT_ACCESS_SECRET ?? process.env.JWT_SECRET )!,
    accessTokenExpiresIn: process.env.JWT_EXPIRES_IN!,
    refreshTokenSecret: ( process.env.JWT_REFRESH_SECRET ?? process.env.REFRESH_TOKEN_SECRET )!,
    refreshTokenExpiresIn: process.env.REFRESH_TOKEN_EXPIRES_IN!
}

import type { UserModel } from "../../../generated/prisma/models.js"
import type { RegisterInput } from "../../modules/auth/auth.validator.js"
import type { GoogleOauthBody } from "../types/googleauthbody.types.js"


interface IUserRepository
{
    getUserById: ( id: string ) => Promise<UserModel | null>
    getUserByEmail: ( email: string ) => Promise<UserModel | null>
    setRefreshToken: ( userId: string, refreshToken: string ) => Promise<boolean>
    createUser: ( user: RegisterInput ) => Promise<UserModel | null>
    logout: ( userId: string ) => Promise<boolean>
    setUserPassword: ( userId: string, password: string ) => Promise<boolean>
    getUserByGoogleId: ( googleId: string ) => Promise<UserModel | null>
    loginWithGoogle: ( data: GoogleOauthBody ) => Promise<UserModel | null>
    linkWithGoogle: ( userId: string, googleId: string ) => Promise<UserModel | null>
}

export type { IUserRepository }

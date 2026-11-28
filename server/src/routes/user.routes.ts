import { Router } from "express";
import { getCurrentUserController, updateProfileController, uploadProfileImageController } from "../modules/user/user.controllers.js";
import { userSchemas } from "../modules/user/user.validator.js";
import { verifyJwt } from "../shared/middlewares/auth.middlewares.js";
import { userLimiter } from "../shared/middlewares/rate_limit.widdlewares.js";
import { profileImageUpload } from "../shared/middlewares/multer.middlewares.js";
import { validate } from "../shared/middlewares/validate.middlewares.js";

const userRouter = Router();

userRouter.use( verifyJwt, userLimiter );
userRouter.get( "/me", getCurrentUserController );
userRouter.patch( "/me", validate( userSchemas.updateProfile ), updateProfileController );
userRouter.post( "/me/profile-image", profileImageUpload, uploadProfileImageController );

export { userRouter };

import { z } from "zod";

const updateProfileSchema = z.object( {
    fullName: z.string().trim().min( 2 ).max( 255 ).optional(),
    email: z.string().trim().email().max( 320 ).toLowerCase().optional(),
} ).strict().refine(
    ( data ) => Object.keys( data ).length > 0,
    { message: "Provide a name or email to update" }
);

export const userSchemas = { updateProfile: updateProfileSchema };
export type UpdateProfileInput = z.infer<typeof updateProfileSchema>;

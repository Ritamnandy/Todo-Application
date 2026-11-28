
import { PrismaPg } from "@prisma/adapter-pg";
import { PrismaClient } from "../../generated/prisma/client.js";


const adapter = new PrismaPg( {
    connectionString: `${ process.env.DATABASE_URL }`,
    max: 10,
    connectionTimeoutMillis: 5000,
    idleTimeoutMillis: 10000,
} );
const prisma = new PrismaClient( { adapter } );

export { prisma };
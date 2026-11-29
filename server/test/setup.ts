// Deterministic local credentials for unit tests; never use these in a deployed app.
process.env.JWT_ACCESS_SECRET ??= "test-access-secret-with-sufficient-length";
process.env.JWT_REFRESH_SECRET ??= "test-refresh-secret-with-sufficient-length";
process.env.JWT_EXPIRES_IN ??= "15m";
process.env.REFRESH_TOKEN_EXPIRES_IN ??= "7d";

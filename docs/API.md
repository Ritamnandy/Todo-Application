# TodoAI API Guide

This document describes the HTTP API calls made by the Flutter client. It is
based on the client services and models in `lib/`; no backend implementation is
included in this workspace. The server should return the response shapes shown
below for the client to parse them correctly.

## Connection and headers

The default development base URL is `http://10.0.2.2:3000` (Android emulator
host access). Override it at build or run time with:

```sh
flutter run --dart-define=API_BASE_URL=https://api.example.com
```

All requests use JSON. The client sends:

```http
Accept: application/json
Content-Type: application/json
```

When an access token is available, the client adds:

```http
Authorization: Bearer <accessToken>
```

On a `401`, the client calls the refresh-token flow, then retries the failed
request once. If refresh fails, it triggers local logout. Requests time out
after 30 seconds.

In the examples below, set a shell variable for the API host:

```sh
BASE_URL="http://localhost:3000"
```

For an Android emulator, use `http://10.0.2.2:3000` instead of localhost.

## Endpoint summary

| Method | Path | Purpose | Request body/query |
| --- | --- | --- | --- |
| `POST` | `/api/v1/auth/register` | Create an account | `fullName`, `email`, `password` |
| `POST` | `/api/v1/auth/login` | Sign in | `email`, `password` |
| `POST` | `/api/v1/auth/google` | Verify native Google sign-in and create app session | `idToken` |
| `POST` | `/api/v1/auth/forgot-password` | Request password reset | `email` |
| `POST` | `/api/v1/auth/reset-password` | Set a new password | `email`, `newPassword`, `confirmPassword`, optional `token` |
| `POST` | `/api/v1/auth/refresh` | Refresh session tokens | `refreshToken` |
| `POST` | `/api/v1/auth/logout` | End server session | none |
| `GET` | `/api/v1/auth/me` | Get current user | none |
| `GET` | `/api/v1/todos` | List tasks | optional filters in query |
| `GET` | `/api/v1/todos/{id}` | Get one task | none |
| `POST` | `/api/v1/todos` | Create a task | task fields |
| `PATCH` | `/api/v1/todos/{id}` | Partially update a task | task fields to update |
| `DELETE` | `/api/v1/todos/{id}` | Delete a task | none |
| `POST` | `/api/v1/ai/chat` | Send a message to the assistant | `message` |

## Authentication

### Register

```sh
curl -X POST "$BASE_URL/api/v1/auth/register" \
  -H 'Content-Type: application/json' \
  -H 'Accept: application/json' \
  -d '{"fullName":"Alex Morgan","email":"alex@example.com","password":"change-me"}'
```

### Login

```sh
curl -X POST "$BASE_URL/api/v1/auth/login" \
  -H 'Content-Type: application/json' \
  -d '{"email":"alex@example.com","password":"change-me"}'
```

Register and login responses are parsed as an authentication result:

```json
{
  "user": {
    "id": "user-123",
    "fullName": "Alex Morgan",
    "email": "alex@example.com",
    "avatarUrl": null,
    "createdAt": "2026-11-23T10:30:00.000Z",
    "emailVerified": true
  },
  "accessToken": "<access-token>",
  "refreshToken": "<refresh-token>"
}
```

For compatibility, the client also accepts `id` as `_id`, `fullName` as
`name`, and `accessToken` as `token`. It stores the access and refresh tokens
locally.

### Current user

```sh
curl "$BASE_URL/api/v1/auth/me" \
  -H "Authorization: Bearer $ACCESS_TOKEN" \
  -H 'Accept: application/json'
```

The response is a user object directly (not wrapped in a `user` property), with
the same fields shown above.

### Google sign-in

1. Flutter's native Google Sign-In SDK returns a Google ID token.
2. The app posts the token to `POST /api/v1/auth/google`.
3. The backend verifies the signature, issuer, expiration, and Web client ID
   audience before looking up the Google `sub` and issuing app JWTs.

Example request:

```sh
curl -X POST "$BASE_URL/api/v1/auth/google" \
  -H 'Content-Type: application/json' \
  -d '{"idToken":"<google-id-token>"}'
```

Set `GOOGLE_CLIENT_ID` on the backend and pass the matching Web client ID to
Flutter with `--dart-define=GOOGLE_SERVER_CLIENT_ID=...`. No client secret is
needed for this verification flow. Existing email accounts are not linked
automatically; users must sign in and use an explicit authenticated linking
flow (not currently implemented).

Successful login returns the same authentication result as password login:

```json
{
  "success": true,
  "statusCode": 200,
  "message": "User logged in successfully",
  "data": {
    "id": "user-123",
    "name": "Alex Morgan",
    "email": "alex@example.com",
    "avatar": null,
    "accessToken": "<application-access-token>",
    "refreshToken": "<application-refresh-token>"
  }
}
```

Invalid or expired tokens return HTTP 401; missing tokens return HTTP 422;
email collisions with a password account return HTTP 409 and require an
explicit authenticated linking flow.

For example, an invalid or expired token returns:

```json
{
  "success": false,
  "statusCode": 401,
  "message": "Invalid or expired Google ID token",
  "error": [],
  "data": null
}
```

### Password reset and logout

```sh
curl -X POST "$BASE_URL/api/v1/auth/forgot-password" \
  -H 'Content-Type: application/json' \
  -d '{"email":"alex@example.com"}'

curl -X POST "$BASE_URL/api/v1/auth/reset-password" \
  -H 'Content-Type: application/json' \
  -d '{"email":"alex@example.com","newPassword":"new-password","confirmPassword":"new-password","token":"<optional-reset-token>"}'

curl -X POST "$BASE_URL/api/v1/auth/logout" \
  -H "Authorization: Bearer $ACCESS_TOKEN"
```

The client does not parse response bodies for these operations. For reset,
`token` is omitted if not supplied. Logout clears local credentials even if the
server request fails.

### Refresh tokens

```sh
curl -X POST "$BASE_URL/api/v1/auth/refresh" \
  -H 'Content-Type: application/json' \
  -d '{"refreshToken":"<refresh-token>"}'
```

The response uses the authentication-result shape. The client reads the refresh
token from secure storage and saves the returned tokens.

## Tasks

### Task fields

```json
{
  "id": "task-123",
  "title": "Prepare the demo",
  "description": "Review the final slides",
  "priority": "medium",
  "status": "pending",
  "dueDate": "2026-11-24",
  "dueTime": "14:30",
  "createdAt": "2026-11-23T10:30:00.000Z",
  "updatedAt": "2026-11-23T10:30:00.000Z",
  "userId": "user-123"
}
```

`id` may be returned as `_id`. Priority values are `low`, `medium`, and
`high`. Status values are `pending`, `in_progress`, and `completed`. Dates use
`YYYY-MM-DD`; times use 24-hour `HH:mm` format.

### List tasks

```sh
curl "$BASE_URL/api/v1/todos?status=pending&priority=high&search=demo&sort=dueDate" \
  -H "Authorization: Bearer $ACCESS_TOKEN"
```

All query parameters are optional:

| Parameter | Values/use |
| --- | --- |
| `status` | `pending`, `in_progress`, or `completed` |
| `priority` | `low`, `medium`, or `high` |
| `search` | Matches title and/or description |
| `sort` | `none` (default order), `dueDate`, or `priority` |

The client expects a JSON array of task objects. Pagination or a wrapped array
such as `{ "data": [...] }` is not currently handled.

### Get, create, update, and delete

```sh
curl "$BASE_URL/api/v1/todos/task-123" \
  -H "Authorization: Bearer $ACCESS_TOKEN"

curl -X POST "$BASE_URL/api/v1/todos" \
  -H "Authorization: Bearer $ACCESS_TOKEN" \
  -H 'Content-Type: application/json' \
  -d '{"title":"Prepare the demo","description":"Review slides","priority":"medium","dueDate":"2026-11-24","dueTime":"14:30"}'

curl -X PATCH "$BASE_URL/api/v1/todos/task-123" \
  -H "Authorization: Bearer $ACCESS_TOKEN" \
  -H 'Content-Type: application/json' \
  -d '{"status":"completed"}'

curl -X DELETE "$BASE_URL/api/v1/todos/task-123" \
  -H "Authorization: Bearer $ACCESS_TOKEN"
```

Get/create/update return one task object directly. Delete response content is
ignored by the client. For `PATCH`, omitted fields are left unchanged. The
current client omits null fields, so it cannot use this request model to clear
an existing optional description, due date, or due time.

## AI assistant

```sh
curl -X POST "$BASE_URL/api/v1/ai/chat" \
  -H "Authorization: Bearer $ACCESS_TOKEN" \
  -H 'Content-Type: application/json' \
  -d '{"message":"Show my pending tasks"}'
```

The client accepts either response key:

```json
{ "response": "You have three pending tasks." }
```

or:

```json
{ "message": "You have three pending tasks." }
```

The selected value must be a non-empty string. The Flutter app sends the
message to this backend; it does not call an LLM provider directly.

## Errors

For non-2xx responses, the client extracts a message from one of `message`,
`msg`, `error`, `details`, or `detail` when one is available. Keep the error
payload JSON-shaped, for example:

```json
{ "message": "Task title is required" }
```

The client maps `400` to validation, `401` to unauthorized, `403` to forbidden,
`404` and other server errors to server errors, and `429` to a rate-limit
message. The `401` interceptor may refresh and retry once before logging out.

## Client implementation references

- `lib/core/network/api_endpoints.dart`
- `lib/core/network/dio_client.dart`
- `lib/core/network/interceptors/auth_interceptor.dart`
- `lib/features/auth/services/auth_service.dart`
- `lib/features/todos/services/todo_service.dart`
- `lib/features/ai_chat/services/ai_chat_service.dart`

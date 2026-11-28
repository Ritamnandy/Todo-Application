# Taskify API Guide

This document describes the HTTP API implemented in `server/` and called by the
Flutter client in `client/lib/`.

## Connection and headers

The default development base URL is `http://10.0.2.2:3000` (Android emulator
host access). Override it at build or run time with:

```sh
flutter run --dart-define=API_BASE_URL=https://api.example.com
```

Requests use JSON except for the profile-image upload, which uses multipart
form data. The client sends:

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
| `POST` | `/api/v1/auth/register` | Start account registration and send OTP | `fullName`, `email`, `password` |
| `POST` | `/api/v1/auth/verify` | Verify registration OTP and sign in | `email`, `otp` |
| `POST` | `/api/v1/auth/resend-otp` | Resend registration OTP | `email` |
| `POST` | `/api/v1/auth/login` | Sign in | `email`, `password` |
| `POST` | `/api/v1/auth/google` | Verify native Google sign-in and create app session | `idToken` |
| `POST` | `/api/v1/auth/forgot-password` | Request password reset | `email` |
| `POST` | `/api/v1/auth/reset-password` | Set a new password | `token`, `password` |
| `POST` | `/api/v1/auth/refreshtoken` | Refresh session tokens | `refreshToken` |
| `DELETE` | `/api/v1/auth/logout` | End server session | none |
| `GET` | `/api/v1/users/me` | Get current user | none |
| `PATCH` | `/api/v1/users/me` | Update profile name | `fullName` |
| `POST` | `/api/v1/users/me/profile-image` | Upload profile image | multipart `profileImage` |
| `GET` | `/api/v1/todos/all` | List all tasks | none |
| `GET` | `/api/v1/todos` | Filter and page tasks | supported filters in query |
| `POST` | `/api/v1/todos` | Create a task | task fields |
| `PATCH` | `/api/v1/todos/{id}` | Partially update a task | task fields to update |
| `DELETE` | `/api/v1/todos/{id}` | Delete a task | none |
| `POST` | `/api/v1/ai/chat` | Send a message to the assistant | `message`, `conversationId` |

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

Registration returns an accepted message and requires email verification.
Verification and login return the standard response envelope with this
authentication payload under `data`:

```json
{
  "success": true,
  "data": {
    "id": "user-123",
    "name": "Alex Morgan",
    "email": "alex@example.com",
    "avatar": null,
    "accessToken": "<access-token>",
    "refreshToken": "<refresh-token>"
  }
}
```

The client stores the access and refresh tokens locally.

### Verify email

```sh
curl -X POST "$BASE_URL/api/v1/auth/verify" \
  -H 'Content-Type: application/json' \
  -d '{"email":"alex@example.com","otp":"123456"}'
```

### Current user

```sh
curl "$BASE_URL/api/v1/users/me" \
  -H "Authorization: Bearer $ACCESS_TOKEN" \
  -H 'Accept: application/json'
```

The user profile is in the standard response envelope's `data` property.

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
  -d '{"token":"<reset-token>","password":"new-password"}'

curl -X DELETE "$BASE_URL/api/v1/auth/logout" \
  -H "Authorization: Bearer $ACCESS_TOKEN"
```

The client does not parse response bodies for these operations. For reset,
`token` is omitted if not supplied. Logout clears local credentials even if the
server request fails.

### Refresh tokens

```sh
curl -X POST "$BASE_URL/api/v1/auth/refreshtoken" \
  -H 'Content-Type: application/json' \
  -d '{"refreshToken":"<refresh-token>"}'
```

The envelope's `data` contains the new `accessToken` and `refreshToken`. The
client saves those tokens and loads the profile from `/api/v1/users/me`.

## Tasks

### Task fields

```json
{
  "id": "task-123",
  "title": "Prepare the demo",
  "description": "Review the final slides",
  "priority": "medium",
  "status": "pending",
  "dueAt": "2026-11-24T14:30:00.000Z",
  "createdAt": "2026-11-23T10:30:00.000Z",
  "updatedAt": "2026-11-23T10:30:00.000Z",
  "userId": "user-123"
}
```

Priority values are `low`, `medium`, and `high`. Status values are `pending`,
`in_progress`, `completed`, and `cancelled`. `dueAt` is an ISO datetime or
`null`.

### List tasks

```sh
curl "$BASE_URL/api/v1/todos?status=pending&priority=high&q=demo&page=1&pageSize=20&sortBy=dueAt&sortOrder=asc" \
  -H "Authorization: Bearer $ACCESS_TOKEN"
```

All query parameters are optional:

| Parameter | Values/use |
| --- | --- |
| `status` | `pending`, `in_progress`, `completed`, or `cancelled` |
| `priority` | `low`, `medium`, or `high` |
| `q` | Matches title and/or description |
| `dueBefore`, `dueAfter` | ISO datetime bounds |
| `page`, `pageSize` | Page number and size (maximum 100) |
| `sortBy`, `sortOrder` | `createdAt`, `updatedAt`, `dueAt`, or `title`; `asc` or `desc` |

The filtered endpoint returns the task array in `data` with pagination
metadata. The client loads all records from `/api/v1/todos/all` and applies
the app's filters locally.

### Get, create, update, and delete

```sh
curl -X POST "$BASE_URL/api/v1/todos" \
  -H "Authorization: Bearer $ACCESS_TOKEN" \
  -H 'Content-Type: application/json' \
  -d '{"title":"Prepare the demo","description":"Review slides","priority":"medium","dueAt":"2026-11-24T14:30:00.000Z"}'

curl -X PATCH "$BASE_URL/api/v1/todos/task-123" \
  -H "Authorization: Bearer $ACCESS_TOKEN" \
  -H 'Content-Type: application/json' \
  -d '{"status":"completed"}'

curl -X DELETE "$BASE_URL/api/v1/todos/task-123" \
  -H "Authorization: Bearer $ACCESS_TOKEN"
```

Create/update return a task under `data`; delete returns the standard envelope.
There is no individual `GET /todos/{id}` route, so the client resolves details
from `/todos/all`. For `PATCH`, omitted fields are left unchanged; nullable
`description` and `dueAt` can be set to `null` to clear them.

## AI assistant

```sh
curl -X POST "$BASE_URL/api/v1/ai/chat" \
  -H "Authorization: Bearer $ACCESS_TOKEN" \
  -H 'Content-Type: application/json' \
  -d '{"message":"Show my pending tasks","conversationId":"4a8f4a1f-816a-40b5-a3e2-7f6a7140b242"}'
```

```json
{ "success": true, "data": { "message": "You have three pending tasks." } }
```

`message` must be a non-empty string. `conversationId` should be a UUID; reuse
the same value for follow-up messages and send a new one to start a separate
conversation. It is optional for older clients. The backend stores LangGraph
checkpoints in Postgres, scoped to the authenticated user and conversation.
The Flutter app sends the message to this backend; it does not call an LLM
provider directly.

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

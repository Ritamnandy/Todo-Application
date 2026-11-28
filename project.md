# Taskify

Taskify is a task management application with a Flutter mobile client and a TypeScript/Express API. It helps users organize personal tasks and, through an AI chat assistant, find and manage tasks using natural language.

## What it does

- Create, view, update, complete, and delete tasks.
- Organize tasks with descriptions, due dates, priorities (low, medium, high), and statuses (pending, in progress, completed, cancelled).
- Register and sign in with email, verify accounts with one-time codes, reset passwords, or sign in with Google.
- View a task dashboard and manage profile and appearance settings.
- Chat with an AI assistant to ask about personal tasks or request task changes. The assistant uses tools scoped to the authenticated user's tasks.

## Project structure

- `client/` — Flutter app, including authentication, task management, profile, settings, and AI chat features.
- `server/` — Express API, authentication and task services, AI agent, and background email queue workers.
- `docs/` — API documentation.

## Technology

The client uses Dart/Flutter, Provider for state management, GoRouter for navigation, and Dio for API requests. The server uses Node.js, TypeScript, Express, Prisma, and PostgreSQL. Redis supports caching and BullMQ-based email jobs. The AI assistant is built with LangChain/LangGraph and Groq; Google sign-in is verified by the backend. Email and profile image services depend on the corresponding server integrations and configuration.

## Data and security

Each task belongs to a user, and AI task operations are scoped to the authenticated account. The API uses access and refresh tokens, request validation, rate limiting, and standard security middleware. Configure credentials and service URLs in local environment files; do not commit secrets.

## Getting started

See `client/README.md` and `docs/API.md` for client configuration and API details. The server requires its environment variables, PostgreSQL, and Redis to be configured before it can run. Install the relevant dependencies in `client/` and `server/`, then start each component using its package tooling.

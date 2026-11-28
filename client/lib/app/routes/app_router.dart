import 'package:go_router/go_router.dart';
import 'package:client/app/routes/app_shell.dart';
import 'package:client/features/auth/providers/auth_provider.dart';
import 'package:client/features/auth/screens/email_verification_screen.dart';
import 'package:client/features/auth/screens/forgot_password_screen.dart';
import 'package:client/features/auth/screens/login_screen.dart';
import 'package:client/features/auth/screens/register_screen.dart';
import 'package:client/features/auth/screens/reset_password_screen.dart';
import 'package:client/features/auth/screens/splash_screen.dart';
import 'package:client/features/ai_chat/screens/ai_chat_screen.dart';
import 'package:client/features/home/screens/home_screen.dart';
import 'package:client/features/profile/screens/edit_profile_screen.dart';
import 'package:client/features/profile/screens/profile_screen.dart';
import 'package:client/features/settings/screens/settings_screen.dart';
import 'package:client/features/todos/screens/create_todo_screen.dart';
import 'package:client/features/todos/screens/edit_todo_screen.dart';
import 'package:client/features/todos/screens/todo_detail_screen.dart';
import 'package:client/features/todos/screens/todo_list_screen.dart';
import 'package:client/core/network/dio_client.dart';
import 'package:client/core/storage/secure_storage.dart';
import 'package:client/features/auth/services/auth_service.dart';

/// Application router configured with [GoRouter].
///
/// Authentication-aware redirects:
/// - Unauthenticated users cannot access protected routes (home, todos, AI
///   chat, profile, settings) and are redirected to /login.
/// - Authenticated users cannot access auth routes (login, register, etc.)
///   and are redirected to /home.
GoRouter createAppRouter(AuthProvider auth) => GoRouter(
  initialLocation: '/splash',
  refreshListenable: auth,
  redirect: (context, state) {
    // While the authentication state is being restored (splash), do not
    // redirect so the splash screen can render.
    if (!auth.isInitialized) return null;

    final isAuthenticated = auth.isAuthenticated;
    final location = state.matchedLocation;

    final authRoutes = const {
      '/login',
      '/register',
      '/forgot-password',
      '/reset-password',
      '/email-verification',
    };
    final isAuthRoute = authRoutes.contains(location);
    // final isProtected =
    //     location == '/home' ||
    //     location == '/todos' ||
    //     location.startsWith('/todos/') ||
    //     location == '/ai-chat' ||
    //     location == '/profile' ||
    //     location == '/settings';

    if (!isAuthenticated) {
      if (isAuthRoute) return null;
      return '/login';
    }

    if (isAuthenticated && isAuthRoute) return '/home';
    return null;
  },
  routes: [
    GoRoute(path: '/splash', builder: (context, state) => const SplashScreen()),
    GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
    GoRoute(
      path: '/register',
      builder: (context, state) => const RegisterScreen(),
    ),
    GoRoute(
      path: '/forgot-password',
      builder: (context, state) => const ForgotPasswordScreen(),
    ),
    GoRoute(
      path: '/reset-password',
      builder: (context, state) =>
          ResetPasswordScreen(token: state.uri.queryParameters['token']),
    ),
    GoRoute(
      path: '/email-verification',
      builder: (context, state) => const EmailVerificationScreen(),
    ),
    // -----------------------------------------------------------------
    // Protected routes
    // -----------------------------------------------------------------
    GoRoute(
      path: '/todos/create',
      builder: (context, state) => const CreateTodoScreen(),
    ),
    GoRoute(
      path: '/todos/:id',
      builder: (context, state) =>
          TodoDetailScreen(todoId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/todos/:id/edit',
      builder: (context, state) =>
          EditTodoScreen(todoId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/profile/edit',
      builder: (context, state) => const EditProfileScreen(),
    ),
    ShellRoute(
      builder: (context, state, child) =>
          AppShell(location: state.matchedLocation, child: child),
      routes: [
        GoRoute(path: '/home', builder: (context, state) => const HomeScreen()),
        GoRoute(
          path: '/todos',
          builder: (context, state) => const TodoListScreen(),
        ),
        GoRoute(
          path: '/ai-chat',
          builder: (context, state) => const AiChatScreen(),
        ),
        GoRoute(
          path: '/profile',
          builder: (context, state) => const ProfileScreen(),
        ),
        GoRoute(
          path: '/settings',
          builder: (context, state) => const SettingsScreen(),
        ),
      ],
    ),
  ],
);

// Kept for router-level tests and existing consumers. The app itself creates
// a provider-backed router in MyApp so authentication changes refresh routes.
final _testSecureStorage = SecureStorage(InMemorySecureStorageBackend());
final GoRouter appRouter = createAppRouter(
  AuthProvider(
    authService: AuthService(
      dioClient: DioClient(baseUrl: ''),
      secureStorage: _testSecureStorage,
    ),
    secureStorage: _testSecureStorage,
  ),
);

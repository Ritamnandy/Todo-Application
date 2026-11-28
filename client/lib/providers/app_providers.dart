import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:client/core/network/api_endpoints.dart';
import 'package:client/core/network/dio_client.dart';
import 'package:client/core/storage/secure_storage.dart';
import 'package:client/features/ai_chat/providers/ai_chat_provider.dart';
import 'package:client/features/ai_chat/services/ai_chat_service.dart';
import 'package:client/features/auth/providers/auth_provider.dart';
import 'package:client/features/auth/services/auth_service.dart';
import 'package:client/features/home/providers/home_provider.dart';
import 'package:client/features/profile/providers/profile_provider.dart';
import 'package:client/features/settings/providers/theme_provider.dart';
import 'package:client/features/todos/providers/todo_provider.dart';
import 'package:client/features/todos/services/todo_service.dart';

/// Shared Dio client instance used by all API services.
final DioClient dioClient = DioClient(baseUrl: ApiEndpoints.baseUrl);

/// Shared secure storage instance.
final SecureStorage secureStorage = SecureStorage.instance;

/// API services (singletons for the lifetime of the app).
final AuthService authService = AuthService(
  dioClient: dioClient,
  secureStorage: secureStorage,
);
final TodoService todoService = TodoService(dioClient: dioClient);
final AiChatService aiChatService = AiChatService(dioClient: dioClient);

/// List of providers registered with [MultiProvider].
///
/// Providers are created lazily on first access. The [AuthProvider] wires
/// itself into the [DioClient] so the network layer can attach tokens,
/// refresh on 401, and trigger logout when authentication fails.
final List<SingleChildWidget> appProvidersList = [
  ChangeNotifierProvider(
    create: (_) {
      final provider = AuthProvider(
        authService: authService,
        secureStorage: secureStorage,
      );
      dioClient.setAuthHandlers(
        accessTokenProvider: () => provider.accessToken,
        onRefreshToken: provider.refreshToken,
        onAuthFailure: provider.handleAuthFailure,
      );
      return provider;
    },
  ),
  ChangeNotifierProvider(create: (_) => TodoProvider(todoService: todoService)),
  ChangeNotifierProvider(
    create: (_) => AiChatProvider(aiChatService: aiChatService),
  ),
  ChangeNotifierProvider(create: (_) => HomeProvider(todoService: todoService)),
  ChangeNotifierProvider(
    create: (_) =>
        ProfileProvider(authService: authService, secureStorage: secureStorage),
  ),
  ChangeNotifierProvider(create: (_) => ThemeProvider()),
];

/// Wraps [child] with all application providers.
Widget applyProviders({required Widget child}) =>
    MultiProvider(providers: appProvidersList, child: child);

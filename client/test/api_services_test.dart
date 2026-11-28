import 'package:client/core/network/api_endpoints.dart';
import 'package:client/core/network/dio_client.dart';
import 'package:client/core/storage/secure_storage.dart';
import 'package:client/features/auth/services/auth_service.dart';
import 'package:client/features/ai_chat/services/ai_chat_service.dart';
import 'package:client/features/todos/models/todo_model.dart';
import 'package:client/features/todos/services/todo_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('AI chat sends the conversation ID with each message', () async {
    final client = DioClient(baseUrl: 'https://server.test');
    RequestOptions? request;
    client.dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          request = options;
          handler.resolve(
            Response(
              requestOptions: options,
              data: {
                'success': true,
                'data': {'message': 'The follow-up answer'},
              },
            ),
          );
        },
      ),
    );
    final service = AiChatService(dioClient: client);

    final reply = await service.sendMessage(
      'What did I ask earlier?',
      conversationId: '4a8f4a1f-816a-40b5-a3e2-7f6a7140b242',
    );

    expect(request?.path, ApiEndpoints.aiChat);
    expect(request?.data, {
      'message': 'What did I ask earlier?',
      'conversationId': '4a8f4a1f-816a-40b5-a3e2-7f6a7140b242',
    });
    expect(reply, 'The follow-up answer');
  });

  test(
    'login posts to the server route and unwraps its response envelope',
    () async {
      final client = DioClient(baseUrl: 'https://server.test');
      final storage = SecureStorage(InMemorySecureStorageBackend());
      RequestOptions? request;
      client.dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            request = options;
            handler.resolve(
              Response(
                requestOptions: options,
                data: {
                  'success': true,
                  'data': {
                    'id': 'user-1',
                    'name': 'Test User',
                    'email': 'test@example.com',
                    'accessToken': 'access-token',
                    'refreshToken': 'refresh-token',
                  },
                },
              ),
            );
          },
        ),
      );
      final service = AuthService(dioClient: client, secureStorage: storage);

      final result = await service.login(
        email: 'test@example.com',
        password: 'StrongPass1!',
      );

      expect(request?.method, 'POST');
      expect(request?.path, ApiEndpoints.login);
      expect(request?.data, {
        'email': 'test@example.com',
        'password': 'StrongPass1!',
      });
      expect(result.user.id, 'user-1');
      expect(await storage.readAccessToken(), 'access-token');
      expect(await storage.readRefreshToken(), 'refresh-token');
    },
  );

  test('todo list reads the authenticated all-todos route envelope', () async {
    final client = DioClient(baseUrl: 'https://server.test');
    RequestOptions? request;
    client.dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          request = options;
          handler.resolve(
            Response(
              requestOptions: options,
              data: {
                'success': true,
                'data': [
                  {
                    'id': 'todo-1',
                    'title': 'Task',
                    'priority': 'high',
                    'status': 'pending',
                    'dueAt': '2026-11-24T14:30:00.000Z',
                    'createdAt': '2026-11-23T10:30:00.000Z',
                    'updatedAt': '2026-11-23T10:30:00.000Z',
                    'userId': 'user-1',
                  },
                ],
              },
            ),
          );
        },
      ),
    );
    final service = TodoService(dioClient: client);

    final todos = await service.getTodos();

    expect(request?.method, 'GET');
    expect(request?.path, ApiEndpoints.allTodos);
    expect(todos, hasLength(1));
    expect(todos.single.id, 'todo-1');
    expect(todos.single.priority, TodoPriority.high);
  });

  test('logout uses DELETE as registered by the server', () async {
    final client = DioClient(baseUrl: 'https://server.test');
    final storage = SecureStorage(InMemorySecureStorageBackend());
    RequestOptions? request;
    client.dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          request = options;
          handler.resolve(Response(requestOptions: options, data: {}));
        },
      ),
    );
    final service = AuthService(dioClient: client, secureStorage: storage);
    await storage.writeAccessToken('access-token');

    await service.logout();

    expect(request?.method, 'DELETE');
    expect(request?.path, ApiEndpoints.logout);
    expect(await storage.readAccessToken(), isNull);
  });

  test('profile update patches the registered user route', () async {
    final client = DioClient(baseUrl: 'https://server.test');
    final storage = SecureStorage(InMemorySecureStorageBackend());
    RequestOptions? request;
    client.dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          request = options;
          handler.resolve(
            Response(
              requestOptions: options,
              data: {
                'success': true,
                'data': {
                  'id': 'user-1',
                  'fullName': 'Updated User',
                  'email': 'test@example.com',
                },
              },
            ),
          );
        },
      ),
    );
    final service = AuthService(dioClient: client, secureStorage: storage);

    final user = await service.updateProfile(fullName: 'Updated User');

    expect(request?.method, 'PATCH');
    expect(request?.path, ApiEndpoints.updateProfile);
    expect(request?.data, {'fullName': 'Updated User'});
    expect(user.fullName, 'Updated User');
  });
}

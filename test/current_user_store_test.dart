import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nasij/features/auth/profile/current_user_api_client.dart';
import 'package:nasij/features/auth/profile/current_user_store.dart';
import 'package:nasij/features/auth/session/auth_session.dart';

const _validUserIdA = '45bd63bb-9811-4f27-bd48-86749548ad99';
const _validUserIdB = '83bd63bb-9811-4f27-bd48-86749548ad99';

AuthSession _session(String id, String token) => AuthSession(
  accessToken: token,
  expiresAtUtc: DateTime.utc(2099, 1, 1),
  userId: id,
  name: 'Session name',
  email: 'session@example.com',
  role: 1,
);

Map<String, Object?> _profile(String id) => {
  'id': id,
  'name': 'Current user',
  'email': 'current@example.com',
  'accountStatus': 12,
  'role': 91,
  'createdAtUtc': '2024-01-01T00:00:00Z',
  'lastLoginAtUtc': null,
  'customerType': null,
  'phoneNumber': null,
  'preferences': null,
  'specialization': null,
  'bio': null,
  'experienceYears': null,
  'factoryName': null,
  'country': null,
  'city': null,
  'address': null,
  'productionCapacityPerMonth': null,
};

Future<void> _settleAsync() => Future<void>.delayed(Duration.zero);

void main() {
  test(
    'signed-out store makes no request and an established session loads once',
    () async {
      var requests = 0;
      final client = MockClient((_) async {
        requests++;
        return http.Response(jsonEncode(_profile(_validUserIdA)), 200);
      });
      final api = CurrentUserApiClient(httpClient: client);
      final sessions = AuthSessionStore();
      final users = CurrentUserStore(
        authSessionStore: sessions,
        apiClient: api,
      );
      addTearDown(users.dispose);
      addTearDown(sessions.dispose);
      addTearDown(client.close);

      expect(users.status, CurrentUserLoadStatus.signedOut);
      expect(users.currentUser, isNull);
      await _settleAsync();
      expect(requests, 0);

      final session = _session(_validUserIdA, 'token-a');
      sessions.establish(session);
      await _settleAsync();
      await _settleAsync();
      expect(requests, 1);
      expect(users.status, CurrentUserLoadStatus.loaded);
      expect(users.currentUser!.id, _validUserIdA);

      // Reads and repeated establishment of the same session do not reload it.
      sessions.establish(session);
      expect(users.currentUser!.id, _validUserIdA);
      expect(users.status, CurrentUserLoadStatus.loaded);
      await _settleAsync();
      expect(requests, 1);
    },
  );

  test('current-session 401 clears the session and profile', () async {
    final client = MockClient((_) async => http.Response('unreadable', 401));
    final api = CurrentUserApiClient(httpClient: client);
    final sessions = AuthSessionStore();
    final users = CurrentUserStore(authSessionStore: sessions, apiClient: api);
    addTearDown(users.dispose);
    addTearDown(sessions.dispose);
    addTearDown(client.close);

    sessions.establish(_session(_validUserIdA, 'token-a'));
    await _settleAsync();
    await _settleAsync();

    expect(sessions.currentSession, isNull);
    expect(users.status, CurrentUserLoadStatus.signedOut);
    expect(users.currentUser, isNull);
    expect(users.failureKind, isNull);
  });

  test(
    'profile network failure keeps session and can be retried manually',
    () async {
      var requests = 0;
      final client = MockClient((_) async {
        requests++;
        if (requests == 1) throw http.ClientException('offline');
        return http.Response(jsonEncode(_profile(_validUserIdA)), 200);
      });
      final api = CurrentUserApiClient(httpClient: client);
      final sessions = AuthSessionStore();
      final users = CurrentUserStore(
        authSessionStore: sessions,
        apiClient: api,
      );
      addTearDown(users.dispose);
      addTearDown(sessions.dispose);
      addTearDown(client.close);

      final session = _session(_validUserIdA, 'token-a');
      sessions.establish(session);
      await _settleAsync();
      await _settleAsync();
      expect(sessions.currentSession, same(session));
      expect(users.status, CurrentUserLoadStatus.failed);
      expect(users.failureKind, CurrentUserFailureKind.network);
      expect(requests, 1);

      await users.retry();
      expect(users.status, CurrentUserLoadStatus.loaded);
      expect(users.currentUser!.id, _validUserIdA);
      expect(requests, 2);
    },
  );

  test(
    'profile missing a contract key fails recoverably and retry succeeds',
    () async {
      var requests = 0;
      final client = MockClient((_) async {
        requests++;
        final body = _profile(_validUserIdA);
        if (requests == 1) body.remove('phoneNumber');
        return http.Response(jsonEncode(body), 200);
      });
      final api = CurrentUserApiClient(httpClient: client);
      final sessions = AuthSessionStore();
      final users = CurrentUserStore(
        authSessionStore: sessions,
        apiClient: api,
      );
      addTearDown(users.dispose);
      addTearDown(sessions.dispose);
      addTearDown(client.close);

      final session = _session(_validUserIdA, 'token-a');
      sessions.establish(session);
      await _settleAsync();
      await _settleAsync();
      expect(sessions.currentSession, same(session));
      expect(users.currentUser, isNull);
      expect(users.status, CurrentUserLoadStatus.failed);
      expect(users.failureKind, CurrentUserFailureKind.unreadable);

      await users.retry();
      expect(sessions.currentSession, same(session));
      expect(users.status, CurrentUserLoadStatus.loaded);
      expect(users.currentUser!.id, _validUserIdA);
      expect(users.currentUser!.phoneNumber, isNull);
      expect(requests, 2);
    },
  );

  test('profile id mismatch is a recoverable failure', () async {
    final client = MockClient((_) async {
      return http.Response(jsonEncode(_profile(_validUserIdB)), 200);
    });
    final api = CurrentUserApiClient(httpClient: client);
    final sessions = AuthSessionStore();
    final users = CurrentUserStore(authSessionStore: sessions, apiClient: api);
    addTearDown(users.dispose);
    addTearDown(sessions.dispose);
    addTearDown(client.close);

    sessions.establish(_session(_validUserIdA, 'token-a'));
    await _settleAsync();
    await _settleAsync();

    expect(sessions.currentSession, isNotNull);
    expect(users.currentUser, isNull);
    expect(users.status, CurrentUserLoadStatus.failed);
    expect(users.failureKind, CurrentUserFailureKind.unreadable);
  });

  test(
    'late success for an older session cannot replace the current profile',
    () async {
      final responses = <Completer<http.Response>>[];
      final client = MockClient((_) {
        final response = Completer<http.Response>();
        responses.add(response);
        return response.future;
      });
      final api = CurrentUserApiClient(httpClient: client);
      final sessions = AuthSessionStore();
      final users = CurrentUserStore(
        authSessionStore: sessions,
        apiClient: api,
      );
      addTearDown(users.dispose);
      addTearDown(sessions.dispose);
      addTearDown(client.close);

      sessions.establish(_session(_validUserIdA, 'token-a'));
      await _settleAsync();
      sessions.establish(_session(_validUserIdB, 'token-b'));
      await _settleAsync();
      expect(responses, hasLength(2));

      responses[1].complete(
        http.Response(jsonEncode(_profile(_validUserIdB)), 200),
      );
      await _settleAsync();
      await _settleAsync();
      responses[0].complete(
        http.Response(jsonEncode(_profile(_validUserIdA)), 200),
      );
      await _settleAsync();
      await _settleAsync();

      expect(sessions.currentSession!.userId, _validUserIdB);
      expect(users.currentUser!.id, _validUserIdB);
      expect(users.status, CurrentUserLoadStatus.loaded);
    },
  );

  test(
    'late 401 for an older session cannot clear the replacement session',
    () async {
      final responses = <Completer<http.Response>>[];
      final client = MockClient((_) {
        final response = Completer<http.Response>();
        responses.add(response);
        return response.future;
      });
      final api = CurrentUserApiClient(httpClient: client);
      final sessions = AuthSessionStore();
      final users = CurrentUserStore(
        authSessionStore: sessions,
        apiClient: api,
      );
      addTearDown(users.dispose);
      addTearDown(sessions.dispose);
      addTearDown(client.close);

      sessions.establish(_session(_validUserIdA, 'token-a'));
      await _settleAsync();
      sessions.establish(_session(_validUserIdB, 'token-b'));
      await _settleAsync();
      expect(responses, hasLength(2));

      responses[0].complete(http.Response('not json', 401));
      responses[1].complete(
        http.Response(jsonEncode(_profile(_validUserIdB)), 200),
      );
      await _settleAsync();
      await _settleAsync();
      await _settleAsync();

      expect(sessions.currentSession!.userId, _validUserIdB);
      expect(users.currentUser!.id, _validUserIdB);
      expect(users.status, CurrentUserLoadStatus.loaded);
    },
  );
}
